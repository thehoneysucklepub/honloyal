module Api
  module V1
    class MembershipsController < ApplicationController
      before_action :authenticate_user!, except: [:webhook]

      # GET /api/v1/membership/status
      def status
        membership = current_user.membership
        render json: { membership: membership_payload(membership) }, status: :ok
      end

      # POST /api/v1/membership/subscribe
      def subscribe
        membership = current_user.membership

        if membership&.active?
          return render json: { error: "You already have an active Honeysuckle+ membership" }, status: :unprocessable_entity
        end

        # Check founding member cap (200 members)
        plus_count = Membership.plus_members.count
        is_founding = plus_count < 200

        # Initialize Paystack transaction
        result = PaystackService.initialize_transaction(
          email:    current_user.email || "#{current_user.member_number}@honeysuckle.com",
          amount:   8000, # GHS 80.00 in pesewas
          metadata: {
            user_id:        current_user.id,
            member_number:  current_user.member_number,
            founding_member: is_founding,
            payment_type:   "membership_fee"
          }
        )

        unless result[:status]
          return render json: { error: "Payment initialization failed" }, status: :unprocessable_entity
        end

        render json: {
          message:          "Payment initialized",
          authorization_url: result[:data][:authorization_url],
          reference:        result[:data][:reference],
          founding_member:  is_founding,
          slots_remaining:  [200 - plus_count, 0].max
        }, status: :ok
      end

      # POST /api/v1/membership/cancel
      def cancel
        membership = current_user.membership

        unless membership&.active?
          return render json: { error: "No active membership found" }, status: :unprocessable_entity
        end

        membership.update!(status: :cancelled)
        log_audit(action: "membership_cancelled", resource: "Membership", resource_id: membership.id)

        render json: { message: "Membership cancelled successfully" }, status: :ok
      end

      # POST /api/v1/membership/webhook
      def webhook
        payload = request.body.read
        sig_header = request.headers["X-Paystack-Signature"]

        unless PaystackService.verify_webhook(payload, sig_header)
          return render json: { error: "Invalid signature" }, status: :unauthorized
        end

        event = JSON.parse(payload)

        if event["event"] == "charge.success"
          handle_successful_payment(event["data"])
        end

        render json: { status: "ok" }, status: :ok
      rescue JSON::ParserError
        render json: { error: "Invalid payload" }, status: :bad_request
      end

      private

      def handle_successful_payment(data)
        metadata = data["metadata"] || {}
        user = User.find_by(id: metadata["user_id"])
        return unless user

        is_founding = metadata["founding_member"] == true
        plus_count  = Membership.plus_members.count

        membership = user.membership || user.build_membership
        membership.assign_attributes(
          tier:            :plus,
          status:          :active,
          started_at:      Time.current,
          expires_at:      1.month.from_now,
          monthly_fee:     80.0,
          wings_discount:  27.0,
          founding_member: is_founding && plus_count < 200,
          paystack_customer_code: data["customer"]&.dig("customer_code")
        )
        membership.save!

        Payment.create!(
          user:                    user,
          amount:                  data["amount"].to_f / 100,
          currency:                "GHS",
          status:                  :success,
          payment_type:            :membership_fee,
          paystack_reference:      data["reference"],
          paystack_transaction_id: data["id"]&.to_s,
          metadata:                metadata.to_json
        )

        AuditLog.log(
          action:      "membership_activated",
          resource:    "Membership",
          resource_id: membership.id,
          user:        user,
          metadata:    { reference: data["reference"], founding: is_founding }
        )
      end

      def membership_payload(membership)
        return { tier: "rewards", status: "none" } unless membership
        {
          tier:            membership.tier,
          status:          membership.status,
          started_at:      membership.started_at,
          expires_at:      membership.expires_at,
          days_remaining:  membership.days_remaining,
          founding_member: membership.founding_member,
          monthly_fee:     membership.monthly_fee,
          wings_discount:  membership.wings_discount
        }
      end
    end
  end
end