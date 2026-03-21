class Point < ApplicationRecord
  # Enums
  enum :transaction_type, {
    earned: 0,
    redeemed: 1,
    bonus: 2,
    adjusted: 3,
    expired: 4
  }

  # Associations
  belongs_to :user
  belongs_to :branch
  belongs_to :awarded_by_user, class_name: "User", foreign_key: "awarded_by", optional: true

  # Validations
  validates :user_id, presence: true
  validates :branch_id, presence: true
  validates :points, presence: true, numericality: { other_than: 0 }
  validates :transaction_type, presence: true
  validates :reference, uniqueness: true, allow_blank: true

  # Scopes
  scope :earned, -> { where(transaction_type: :earned) }
  scope :redeemed, -> { where(transaction_type: :redeemed) }
  scope :bonus, -> { where(transaction_type: :bonus) }
  scope :recent, -> { order(created_at: :desc) }

  # Callbacks
  before_create :generate_reference

  def self.calculate_points(spend_amount)
    (spend_amount / 5).floor
  end

  private

  def generate_reference
    self.reference ||= "PT#{SecureRandom.alphanumeric(10).upcase}"
  end
end