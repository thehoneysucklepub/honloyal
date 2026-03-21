class Reward < ApplicationRecord
  # Enums
  enum :reward_type, {
    food: 0,
    drink: 1,
    discount: 2,
    experience: 3
  }

  # Associations
  has_many :redemptions, dependent: :destroy

  # Validations
  validates :name, presence: true, uniqueness: { case_sensitive: false }
  validates :points_required, presence: true, numericality: { greater_than: 0 }
  validates :reward_type, presence: true
  validates :stock_limit, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true

  # Scopes
  scope :active, -> { where(is_active: true) }
  scope :inactive, -> { where(is_active: false) }
  scope :by_points, -> { order(points_required: :asc) }

  def in_stock?
    return true if stock_limit.nil?
    stock_limit > redemptions.where(status: :approved).count
  end

  def remaining_stock
    return nil if stock_limit.nil?
    stock_limit - redemptions.where(status: :approved).count
  end
end