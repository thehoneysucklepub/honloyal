module Api
  module V1
    class AuthController < ApplicationController
      skip_before_action :authenticate_user!, raise: false
      wrap_parameters false

      # POST /api/v1/auth/register
      def register
        user = User.new(register_params)
        user.role = :customer

        if user.save
          otp_type = user.phone.present? ? :phone_verification : :email_verification
          otp = ::OtpCode.generate_for(
            type: otp_type,
            phone: user.phone,
            email: user.email,
            user: user
          )

          Rails.logger.info "OTP for #{user.email || user.phone}: #{otp.code}"
          OtpMailer.send_otp(user.email, otp.code, otp_type).deliver_later if user.email.present?

          render json: {
            message: "Registration successful. Please verify your account.",
            user_id: user.id,
            verification_type: otp_type
          }, status: :created
        else
          render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # POST /api/v1/auth/login
      def login
        user = find_user_by_identifier
        return render json: { error: "Invalid credentials" }, status: :unauthorized unless user
        return render json: { error: "Account is deactivated" }, status: :unauthorized unless user.is_active?
        return render json: { error: "Invalid credentials" }, status: :unauthorized unless user.authenticate(params[:password])

        tokens = generate_tokens(user)
        log_audit(action: "login", resource: "User", resource_id: user.id) rescue nil

        render json: {
          message: "Login successful",
          user: user_payload(user),
          **tokens
        }, status: :ok
      end

      # POST /api/v1/auth/refresh
      def refresh
        token = ::RefreshToken.find_by(token: params[:refresh_token])

        return render json: { error: "Invalid refresh token" }, status: :unauthorized unless token
        return render json: { error: "Refresh token expired" }, status: :unauthorized if token.expired?
        return render json: { error: "Refresh token revoked" }, status: :unauthorized if token.revoked?

        token.revoke!
        new_tokens = generate_tokens(token.user)

        render json: { message: "Token refreshed", **new_tokens }, status: :ok
      end

      # POST /api/v1/auth/logout
      def logout
        authenticate_user!
        return if performed?

        ::RefreshToken.find_by(token: params[:refresh_token])&.revoke!
        log_audit(action: "logout", resource: "User", resource_id: current_user.id) rescue nil

        render json: { message: "Logged out successfully" }, status: :ok
      end

      # POST /api/v1/auth/send_otp
      def send_otp
        identifier = params[:phone] || params[:email]
        return render json: { error: "Phone or email required" }, status: :bad_request if identifier.blank?

        user = ::User.find_by(phone: params[:phone]) || ::User.find_by(email: params[:email]&.downcase)
        return render json: { error: "User not found" }, status: :not_found unless user

        otp = ::OtpCode.generate_for(
          type: :login,
          phone: params[:phone],
          email: params[:email],
          user: user
        )

        Rails.logger.info "Login OTP for #{identifier}: #{otp.code}"
        OtpMailer.send_otp(user.email, otp.code, :login).deliver_later if user.email.present?

        render json: { message: "OTP sent successfully" }, status: :ok
      end

      # POST /api/v1/auth/verify_otp
      def verify_otp
        identifier = params[:phone] || params[:email]
        return render json: { error: "Phone or email required" }, status: :bad_request if identifier.blank?
        return render json: { error: "OTP code required" }, status: :bad_request if params[:code].blank?

        otp = ::OtpCode.active
                       .where(code_type: params[:otp_type] || :login)
                       .where(phone: params[:phone])
                       .or(::OtpCode.active.where(code_type: params[:otp_type] || :login).where(email: params[:email]&.downcase))
                       .last

        return render json: { error: "OTP not found or expired" }, status: :not_found unless otp

        result = otp.verify!(params[:code])

        unless result[:success]
          return render json: { error: result[:error] }, status: :unprocessable_entity
        end

        user = otp.user
        if params[:otp_type] == "phone_verification"
          user.update!(phone_verified: true)
        elsif params[:otp_type] == "email_verification"
          user.update!(email_verified: true)
        end

        tokens = generate_tokens(user)
        render json: {
          message: "OTP verified successfully",
          user: user_payload(user),
          **tokens
        }, status: :ok
      end

      # GET /api/v1/auth/me
      def me
        authenticate_user!
        return if performed?
        render json: { user: user_payload(current_user) }, status: :ok
      end

      # GET /api/v1/auth/branches
      def branches
        branches = Branch.active.select(:id, :name, :address)
        render json: { branches: branches }, status: :ok
      end

      private

      def register_params
        params.permit(:first_name, :last_name, :email, :phone, :password, :password_confirmation, :preferred_branch_id)
      end

      def find_user_by_identifier
        if params[:email].present?
          ::User.find_by(email: params[:email].downcase)
        elsif params[:phone].present?
          ::User.find_by(phone: params[:phone])
        end
      end

      def generate_tokens(user)
        access_token = ::JwtConfig.encode({ user_id: user.id, role: user.role })
        refresh_token = ::RefreshToken.generate_for(
          user,
          ip_address: request.remote_ip,
          user_agent: request.user_agent
        )
        {
          access_token: access_token,
          refresh_token: refresh_token.token,
          expires_in: ::JwtConfig::EXPIRY_HOURS * 3600
        }
      end

      def user_payload(user)
        {
          id: user.id,
          first_name: user.first_name,
          last_name: user.last_name,
          email: user.email,
          phone: user.phone,
          role: user.role,
          member_number: user.member_number,
          profile_photo: user.profile_photo,
          phone_verified: user.phone_verified,
          email_verified: user.email_verified,
          branch_id: user.branch_id
        }
      end
    end
  end
end