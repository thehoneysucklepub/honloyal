class CreateRefreshTokens < ActiveRecord::Migration[7.2]
  def change
    create_table :refresh_tokens do |t|
      t.integer :user_id, null: false
      t.string :token, null: false
      t.datetime :expires_at, null: false
      t.boolean :revoked, default: false, null: false
      t.string :ip_address
      t.string :user_agent

      t.timestamps
    end

    add_index :refresh_tokens, :user_id
    add_index :refresh_tokens, :token, unique: true
    add_index :refresh_tokens, :expires_at
    add_index :refresh_tokens, :revoked
  end
end