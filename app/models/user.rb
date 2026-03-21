class User < ApplicationRecord
  has_secure_password

  # Enums
  enum :role, {
    customer: 0,
    staff: 1,
    branch_manager: 2,
    super_admin: 3
  }

  # Associations
  belongs_to :branch, optional: true
  belongs_to :preferred_branch, class_name: "Branch", foreign_key: "preferred_branch_id", optional: true
  has_one :membership, dependent: :destroy
  has_many :points, dependent: :destroy
  has_many :redemptions, dependent: :destroy
  has_many :payments, dependent: :destroy
  has_many :refresh_tokens, dependent: :destroy
  has_many :otp_codes, dependent: :destroy
  has_many :qr_codes, dependent: :destroy
  has_many :audit_logs, dependent: :destroy
  has_many :awarded_points, class_name: "Point", foreign_key: "awarded_by", dependent: :nullify

  # Validations
  validates :first_name, presence: true
  validates :last_name, presence: true
  validates :email, uniqueness: { case_sensitive: false }, allow_blank: true,
            format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :phone, uniqueness: true, allow_blank: true
  validates :role, presence: true
  validates :member_number, uniqueness: true, allow_blank: true
  validate :email_or_phone_present
  validate :branch_required_for_staff

  # Callbacks
  before_create :generate_member_number
  before_save :downcase_email

  # Scopes
  scope :active, -> { where(is_active: true) }
  scope :customers, -> { where(role: :customer) }
  scope :staff, -> { where(role: :staff) }
  scope :managers, -> { where(role: :branch_manager) }
  scope :admins, -> { where(role: :super_admin) }

  def full_name
    "#{first_name} #{last_name}"
  end

  def total_points
    points.sum(:points)
  end

  def honeysuckle_plus?
    membership&.active? && membership&.plus?
  end

  private

  def generate_member_number
    loop do
      self.member_number = "HS#{SecureRandom.alphanumeric(8).upcase}"
      break unless User.exists?(member_number: member_number)
    end
  end

  def downcase_email
    self.email = email&.downcase
  end

  def email_or_phone_present
    if email.blank? && phone.blank?
      errors.add(:base, "Email or phone number must be provided")
    end
  end

  def branch_required_for_staff
    if (staff? || branch_manager?) && branch_id.blank?
      errors.add(:branch, "must be assigned for staff and managers")
    end
  end
end