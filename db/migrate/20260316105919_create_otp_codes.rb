class CreateOtpCodes < ActiveRecord::Migration[7.2]
  def change
    create_table :otp_codes do |t|
      t.integer :user_id
      t.string :code, null: false
      t.integer :code_type, default: 0, null: false
      t.datetime :expires_at, null: false
      t.boolean :used, default: false, null: false
      t.string :phone
      t.string :email
      t.integer :attempts, default: 0, null: false

      t.timestamps
    end

    add_index :otp_codes, :user_id
    add_index :otp_codes, :code
    add_index :otp_codes, :phone
    add_index :otp_codes, :email
    add_index :otp_codes, :expires_at
  end
end