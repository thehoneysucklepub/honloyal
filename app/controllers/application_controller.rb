class ApplicationController < ActionController::API
  include ActionController::HttpAuthentication::Token::ControllerMethods

  # REMOVED: before_action :configure_permitted_parameters, if: :devise_controller?
  # This line caused the crash — devise_controller? is not available in ActionController::API.
  # Since you're using JWT auth (not Devise sessions), this callback serves no purpose here.

  # Auth helpers
  def authenticate_user!
    token = extract_token_from_header
    raise JWT::DecodeError, "No token provided" if token.blank?

    decoded = JwtConfig.decode(token)
    @current_user = User.find(decoded[:user_id])

    unless @current_user&.is_active?
      render json: { error: "Account is deactivated" }, status: :unauthorized
      return
    end
  rescue JWT::ExpiredSignature
    render json: { error: "Token has expired. Please log in again." }, status: :unauthorized
  rescue JWT::DecodeError => e
    render json: { error: e.message }, status: :unauthorized
  rescue ActiveRecord::RecordNotFound
    render json: { error: "User not found" }, status: :unauthorized
  end

  def current_user
    @current_user
  end

  def authorize_roles!(*roles)
    authenticate_user!
    return if performed?
    unless roles.map(&:to_s).include?(current_user.role)
      render json: { error: "Access denied" }, status: :forbidden
    end
  end

  def authorize_super_admin!
    authorize_roles!(:super_admin)
  end

  def authorize_manager_or_above!
    authorize_roles!(:branch_manager, :super_admin)
  end

  def authorize_staff_or_above!
    authorize_roles!(:staff, :branch_manager, :super_admin)
  end

  def log_audit(action:, resource:, resource_id: nil, metadata: nil)
    AuditLog.log(
      action: action,
      resource: resource,
      resource_id: resource_id,
      user: current_user,
      branch: current_user&.branch,
      ip_address: request.remote_ip,
      user_agent: request.user_agent,
      metadata: metadata
    )
  rescue StandardError => e
    Rails.logger.error "AuditLog failed: #{e.message}"
  end

  private

  def extract_token_from_header
    header = request.headers["Authorization"]
    header&.split(" ")&.last
  end
end