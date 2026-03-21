class QrCode < ApplicationRecord
  # Associations
  belongs_to :user

  # Validations
  validates :user_id, presence: true
  validates :token, presence: true, uniqueness: true
  validates :expires_at, presence: true

  # Scopes
  scope :active, -> { where(used: false).where("expires_at > ?", Time.current) }
  scope :expired, -> { where("expires_at < ?", Time.current) }
  scope :used, -> { where(used: true) }

  # Callbacks
  before_validation :generate_token, on: :create

  def expired?
    expires_at < Time.current
  end

  def valid_token?
    !used && !expired?
  end

  def mark_used!
    update!(used: true, used_at: Time.current)
  end

  def self.generate_for(user)
    # Expire all previous active QR codes for this user
    where(user: user, used: false).update_all(used: true, used_at: Time.current)

    # Create new QR code valid for 60 seconds
    create!(
      user: user,
      expires_at: 60.seconds.from_now
    )
  end

  private

  def generate_token
    loop do
      self.token = SecureRandom.urlsafe_base64(32)
      break unless QrCode.exists?(token: token)
    end
  end
end