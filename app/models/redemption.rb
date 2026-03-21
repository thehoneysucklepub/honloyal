class Redemption < ApplicationRecord
  # Enums
  enum :status, {
    pending: 0,
    approved: 1,
    rejected: 2,
    cancelled: 3
  }

  # Associations
  belongs_to :user
  belongs_to :reward
  belongs_to :branch
  belongs_to :redeemed_by_user, class_name: "User", foreign_key: "redeemed_by", optional: true

  # Validations
  validates :user_id, presence: true
  validates :reward_id, presence: true
  validates :branch_id, presence: true
  validates :points_spent, presence: true, numericality: { greater_than: 0 }
  validates :reference, uniqueness: true, allow_blank: true

  # Scopes
  scope :pending, -> { where(status: :pending) }
  scope :approved, -> { where(status: :approved) }
  scope :recent, -> { order(created_at: :desc) }

  # Callbacks
  before_create :generate_reference

  private

  def generate_reference
    self.reference ||= "RD#{SecureRandom.alphanumeric(10).upcase}"
  end
end