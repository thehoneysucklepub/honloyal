class OtpCode < ApplicationRecord
  # Enums
  # code_type matches: login=0, phone_verification=1, email_verification=2
  enum :code_type, {
    login: 0,
    phone_verification: 1,
    email_verification: 2
  }

  # Associations
  belongs_to :user, optional: true

  # Validations
  validates :code,       presence: true
  validates :code_type,  presence: true
  validates :expires_at, presence: true

  # Scopes
  scope :active,   -> { where(used: false).where("expires_at > ?", Time.current) }
  scope :expired,  -> { where("expires_at <= ?", Time.current) }
  scope :used,     -> { where(used: true) }
  scope :recent,   -> { order(created_at: :desc) }

  MAX_ATTEMPTS = 5
  OTP_EXPIRY_MINUTES = 10
  OTP_LENGTH = 6

  # ─── Class Methods ──────────────────────────────────────────────────────────

  # Called from AuthController:
  #   OtpCode.generate_for(type: :login, phone: "...", email: "...", user: user)
  def self.generate_for(type:, phone: nil, email: nil, user: nil)
    # Expire any existing active OTPs of the same type for this user/contact
    existing = active.where(code_type: type)
    existing = existing.where(phone: phone) if phone.present?
    existing = existing.where(email: email&.downcase) if email.present?
    existing.update_all(used: true)

    create!(
      user:       user,
      code:       generate_code,
      code_type:  type,
      phone:      phone.presence,
      email:      email&.downcase.presence,
      expires_at: OTP_EXPIRY_MINUTES.minutes.from_now,
      used:       false,
      attempts:   0
    )
  end

  # ─── Instance Methods ────────────────────────────────────────────────────────

  def verify!(submitted_code)
    if expired?
      return { success: false, error: "OTP has expired" }
    end

    if used?
      return { success: false, error: "OTP has already been used" }
    end

    if attempts >= MAX_ATTEMPTS
      return { success: false, error: "Too many attempts. Please request a new OTP" }
    end

    if code != submitted_code.to_s.strip
      increment!(:attempts)
      remaining = MAX_ATTEMPTS - attempts
      return { success: false, error: "Invalid OTP code. #{remaining} attempt(s) remaining" }
    end

    # Mark as used
    update!(used: true)
    { success: true }
  end

  def expired?
    expires_at <= Time.current
  end

  def used?
    self[:used]
  end

  def active?
    !used? && !expired?
  end

  def minutes_remaining
    return 0 if expired?
    ((expires_at - Time.current) / 60).ceil
  end

  private

  def self.generate_code
    SecureRandom.random_number(10**OTP_LENGTH).to_s.rjust(OTP_LENGTH, "0")
  end
end