module Api
  module V1
    class CustomersController < ApplicationController
      before_action :authenticate_user!

      # GET /api/v1/customer/profile
      def profile
        render json: { user: customer_profile_payload(current_user) }, status: :ok
      end

      # PUT /api/v1/customer/profile
      def update_profile
        if current_user.update(update_params)
          render json: { message: "Profile updated", user: customer_profile_payload(current_user) }, status: :ok
        else
          render json: { errors: current_user.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # GET /api/v1/customer/points
      def points
        transactions = current_user.points.recent.limit(50)
        render json: {
          total_points: current_user.total_points,
          transactions: transactions.map { |t| point_payload(t) }
        }, status: :ok
      end

      # GET /api/v1/customer/card
      def digital_card
        membership = current_user.membership
        render json: {
          card: {
            member_number:  current_user.member_number,
            full_name:      current_user.full_name,
            role:           current_user.role,
            tier:           membership&.tier || "rewards",
            status:         membership&.status || "inactive",
            total_points:   current_user.total_points,
            founding_member: membership&.founding_member || false,
            profile_photo:  current_user.profile_photo,
            member_since:   current_user.created_at.strftime("%B %Y")
          }
        }, status: :ok
      end

      # POST /api/v1/customer/qr_code
      def generate_qr
        qr = QrCode.generate_for(current_user)
        render json: {
          token:      qr.token,
          expires_at: qr.expires_at,
          expires_in: 60
        }, status: :ok
      end

      # GET /api/v1/customer/redemptions
      def redemptions
        redemptions = current_user.redemptions.includes(:reward, :branch).recent.limit(20)
        render json: {
          redemptions: redemptions.map { |r| redemption_payload(r) }
        }, status: :ok
      end

      # GET /api/v1/customer/rewards
      def available_rewards
        total_points = current_user.total_points
        rewards = Reward.active.by_points
        render json: {
          total_points: total_points,
          rewards: rewards.map { |r| reward_payload(r, total_points) }
        }, status: :ok
      end

      private

      def update_params
        params.permit(:first_name, :last_name, :profile_photo, :preferred_branch_id)
      end

      def customer_profile_payload(user)
        {
          id:                  user.id,
          first_name:          user.first_name,
          last_name:           user.last_name,
          full_name:           user.full_name,
          email:               user.email,
          phone:               user.phone,
          member_number:       user.member_number,
          profile_photo:       user.profile_photo,
          phone_verified:      user.phone_verified,
          email_verified:      user.email_verified,
          total_points:        user.total_points,
          tier:                user.membership&.tier || "rewards",
          member_since:        user.created_at.strftime("%B %Y"),
          preferred_branch_id: user.preferred_branch_id,
          preferred_branch:    user.preferred_branch&.name,
          branch_id:           user.branch_id,
          branch:              user.branch&.name
        }
      end

      def point_payload(point)
        {
          id:               point.id,
          points:           point.points,
          transaction_type: point.transaction_type,
          description:      point.description,
          spend_amount:     point.spend_amount,
          branch:           point.branch&.name,
          date:             point.created_at.strftime("%d %b %Y %H:%M")
        }
      end

      def redemption_payload(redemption)
        {
          id:          redemption.id,
          reward:      redemption.reward&.name,
          branch:      redemption.branch&.name,
          points_spent: redemption.points_spent,
          status:      redemption.status,
          reference:   redemption.reference,
          date:        redemption.created_at.strftime("%d %b %Y %H:%M")
        }
      end

      def reward_payload(reward, total_points)
        {
          id:              reward.id,
          name:            reward.name,
          description:     reward.description,
          points_required: reward.points_required,
          reward_type:     reward.reward_type,
          can_redeem:      total_points >= reward.points_required && reward.in_stock?,
          in_stock:        reward.in_stock?,
          remaining_stock: reward.remaining_stock
        }
      end
    end
  end
end