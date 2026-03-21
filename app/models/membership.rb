class Membership < ApplicationRecord
  # Enums
  enum :tier, {
    rewards: 0,
    plus: 1
  }

  enum :status, {
    inactive: 0,
    active: 1,
    cancelled: 2,
    expired: 3,
    pending: 4
  }

  # Associations
  belongs_to :user

  # Validations
  validates :user_id, presence: true, uniqueness: true
  validates :tier, presence: true
  validates :status, presence: true
  validates :monthly_fee, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :wings_discount, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true

  # Scopes
  scope :active, -> { where(status: :active) }
  scope :plus_members, -> { where(tier: :plus, status: :active) }
  scope :founding_members, -> { where(founding_member: true) }
  scope :expired, -> { where(status: :expired) }

  # Callbacks
  before_create :set_defaults

  def active?
    status == "active"
  end

  def plus?
    tier == "plus"
  end

  def expired?
    expires_at.present? && expires_at < Time.current
  end

  def days_remaining
    return 0 unless expires_at.present?
    [(expires_at - Time.current) / 1.day, 0].max.to_i
  end

  def savings_this_month(visit_count)
    return 0 unless plus? && active?
    visit_count * wings_discount
  end

  private

  def set_defaults
    self.monthly_fee ||= 80.0
    self.wings_discount ||= 27.0
  end
end