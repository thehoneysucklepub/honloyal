class RefreshToken < ApplicationRecord
  belongs_to :user

  validates :user_id, presence: true
  validates :token, presence: true, uniqueness: true
  validates :expires_at, presence: true

  scope :active, -> { where(revoked: false).where("expires_at > ?", Time.current) }
  scope :expired, -> { where("expires_at < ?", Time.current) }
  scope :revoked, -> { where(revoked: true) }

  before_validation :generate_token, on: :create

  def expired?
    expires_at < Time.current
  end

  def valid_token?
    !revoked && !expired?
  end

  def revoke!
    update!(revoked: true)
  end

  def self.generate_for(user, ip_address: nil, user_agent: nil)
    create!(
      user: user,
      expires_at: ENV.fetch("JWT_REFRESH_EXPIRY_DAYS", 30).to_i.days.from_now,
      ip_address: ip_address,
      user_agent: user_agent
    )
  end

  def self.cleanup_expired
    where("expires_at < ?", Time.current).delete_all
  end

  private

  def generate_token
    loop do
      self.token = SecureRandom.urlsafe_base64(64)
      break unless RefreshToken.exists?(token: token)
    end
  end
end