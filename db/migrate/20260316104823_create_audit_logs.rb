class CreateAuditLogs < ActiveRecord::Migration[7.2]
  def change
    create_table :audit_logs do |t|
      t.integer :user_id
      t.string :action, null: false
      t.string :resource, null: false
      t.integer :resource_id
      t.string :ip_address
      t.string :user_agent
      t.text :metadata
      t.integer :branch_id

      t.timestamps
    end

    add_index :audit_logs, :user_id
    add_index :audit_logs, :action
    add_index :audit_logs, :resource
    add_index :audit_logs, :branch_id
    add_index :audit_logs, [:resource, :resource_id]
  end
end