class CreateUsers < ActiveRecord::Migration[7.2]
  def change
    create_table :users do |t|
      t.string :email
      t.string :phone
      t.string :password_digest, null: false
      t.string :first_name, null: false
      t.string :last_name, null: false
      t.integer :role, default: 0, null: false
      t.boolean :is_active, default: true, null: false
      t.integer :branch_id
      t.string :otp_secret
      t.boolean :phone_verified, default: false, null: false
      t.boolean :email_verified, default: false, null: false
      t.string :member_number
      t.string :profile_photo

      t.timestamps
    end

    add_index :users, :email, unique: true
    add_index :users, :phone, unique: true
    add_index :users, :member_number, unique: true
    add_index :users, :role
    add_index :users, :branch_id
  end
end