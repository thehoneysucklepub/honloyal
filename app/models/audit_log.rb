class AuditLog < ApplicationRecord
  # Associations
  belongs_to :user, optional: true
  belongs_to :branch, optional: true

  # Validations
  validates :action, presence: true
  validates :resource, presence: true

  # Scopes
  scope :recent, -> { order(created_at: :desc) }
  scope :for_resource, ->(resource, id) { where(resource: resource, resource_id: id) }
  scope :for_branch, ->(branch_id) { where(branch_id: branch_id) }
  scope :for_user, ->(user_id) { where(user_id: user_id) }

  def self.log(action:, resource:, resource_id: nil, user: nil, branch: nil, ip_address: nil, user_agent: nil, metadata: nil)
    create!(
      action: action,
      resource: resource,
      resource_id: resource_id,
      user_id: user&.id,
      branch_id: branch&.id,
      ip_address: ip_address,
      user_agent: user_agent,
      metadata: metadata&.to_json
    )
  end

  def parsed_metadata
    return {} if metadata.blank?
    JSON.parse(metadata)
  rescue JSON::ParserError
    {}
  end
end