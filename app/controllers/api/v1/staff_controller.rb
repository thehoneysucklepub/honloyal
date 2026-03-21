module Api
  module V1
    class StaffController < ApplicationController
      before_action :authenticate_user!
      before_action :authorize_staff_or_above!

      # POST /api/v1/staff/scan_qr
      def scan_qr
        return render json: { error: "Token required" }, status: :bad_request if params[:token].blank?

        qr = QrCode.active.find_by(token: params[:token])
        return render json: { error: "Invalid or expired QR code" }, status: :not_found unless qr

        customer = qr.user
        qr.mark_used!

        # Auto-assign branch on first QR scan
        if customer.branch_id.nil? && current_user.branch_id.present?
          customer.update(branch_id: current_user.branch_id)
        end

        render json: {
          message:  "QR code verified",
          customer: customer_summary(customer)
        }, status: :ok
      end

      # GET /api/v1/staff/lookup
      def lookup_customer
        identifier = params[:phone] || params[:member_number]
        return render json: { error: "Phone or member number required" }, status: :bad_request if identifier.blank?

        customer = User.find_by(phone: params[:phone]) ||
                   User.find_by(member_number: params[:member_number])

        return render json: { error: "Customer not found" }, status: :not_found unless customer
        return render json: { error: "Not a customer account" }, status: :unprocessable_entity unless customer.customer?

        render json: { customer: customer_summary(customer) }, status: :ok
      end

      # POST /api/v1/staff/award_points
      def award_points
        return render json: { error: "Customer ID required" }, status: :bad_request if params[:customer_id].blank?
        return render json: { error: "Spend amount required" }, status: :bad_request if params[:spend_amount].blank?

        customer = User.find_by(id: params[:customer_id])
        return render json: { error: "Customer not found" }, status: :not_found unless customer
        return render json: { error: "Not a customer account" }, status: :unprocessable_entity unless customer.customer?

        # Auto-assign branch on first transaction
        if customer.branch_id.nil?
          customer.update(branch_id: current_user.branch_id)
        end

        spend_amount = params[:spend_amount].to_f
        return render json: { error: "Invalid spend amount" }, status: :bad_request if spend_amount <= 0

        points_earned = Point.calculate_points(spend_amount)

        # Bonus multiplier for Honeysuckle+ members
        points_earned = (points_earned * 1.5).floor if customer.honeysuckle_plus?

        point = Point.create!(
          user:             customer,
          branch:           current_user.branch || Branch.first,
          points:           points_earned,
          transaction_type: :earned,
          description:      "Purchase at #{current_user.branch&.name || 'Honeysuckle'}",
          spend_amount:     spend_amount,
          awarded_by:       current_user.id
        )

        log_audit(
          action:      "points_awarded",
          resource:    "Point",
          resource_id: point.id,
          metadata:    { customer_id: customer.id, points: points_earned, spend: spend_amount }
        )

        render json: {
          message:       "Points awarded successfully",
          points_earned: points_earned,
          total_points:  customer.total_points,
          customer:      customer_summary(customer)
        }, status: :ok
      end

      # POST /api/v1/staff/redeem
      def process_redemption
        return render json: { error: "Customer ID required" }, status: :bad_request if params[:customer_id].blank?
        return render json: { error: "Reward ID required" }, status: :bad_request if params[:reward_id].blank?

        customer = User.find_by(id: params[:customer_id])
        return render json: { error: "Customer not found" }, status: :not_found unless customer

        reward = Reward.active.find_by(id: params[:reward_id])
        return render json: { error: "Reward not found or inactive" }, status: :not_found unless reward
        return render json: { error: "Reward out of stock" }, status: :unprocessable_entity unless reward.in_stock?

        total_points = customer.total_points
        if total_points < reward.points_required
          return render json: {
            error: "Insufficient points. Customer has #{total_points} points, needs #{reward.points_required}"
          }, status: :unprocessable_entity
        end

        ActiveRecord::Base.transaction do
          redemption = Redemption.create!(
            user:        customer,
            reward:      reward,
            branch:      current_user.branch || Branch.first,
            points_spent: reward.points_required,
            status:      :approved,
            redeemed_by: current_user.id,
            redeemed_at: Time.current
          )

          Point.create!(
            user:             customer,
            branch:           current_user.branch || Branch.first,
            points:           -reward.points_required,
            transaction_type: :redeemed,
            description:      "Redeemed: #{reward.name}",
            awarded_by:       current_user.id
          )

          log_audit(
            action:      "reward_redeemed",
            resource:    "Redemption",
            resource_id: redemption.id,
            metadata:    { customer_id: customer.id, reward: reward.name, points: reward.points_required }
          )

          render json: {
            message:          "Reward redeemed successfully",
            reward:           reward.name,
            points_spent:     reward.points_required,
            remaining_points: customer.total_points - reward.points_required,
            reference:        redemption.reference
          }, status: :ok
        end
      end

      private

      def customer_summary(customer)
        {
          id:              customer.id,
          full_name:       customer.full_name,
          member_number:   customer.member_number,
          phone:           customer.phone,
          total_points:    customer.total_points,
          tier:            customer.membership&.tier || "rewards",
          membership_status: customer.membership&.status || "none",
          honeysuckle_plus: customer.honeysuckle_plus?
        }
      end
    end
  end
end