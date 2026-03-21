class Payment < ApplicationRecord
  # Enums
  enum :status, {
    pending: 0,
    success: 1,
    failed: 2,
    refunded: 3
  }

  enum :payment_type, {
    membership_fee: 0,
    renewal: 1
  }

  # Associations
  belongs_to :user
  belongs_to :branch, optional: true

  # Validations
  validates :user_id, presence: true
  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :currency, presence: true
  validates :status, presence: true
  validates :payment_type, presence: true
  validates :paystack_reference, uniqueness: true, allow_blank: true
  validates :paystack_transaction_id, uniqueness: true, allow_blank: true

  # Scopes
  scope :successful, -> { where(status: :success) }
  scope :pending, -> { where(status: :pending) }
  scope :recent, -> { order(created_at: :desc) }

  # Callbacks
  before_create :set_currency

  def parsed_metadata
    return {} if metadata.blank?
    JSON.parse(metadata)
  rescue JSON::ParserError
    {}
  end

  private

  def set_currency
    self.currency ||= "GHS"
  end
end