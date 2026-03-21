class CreateMemberships < ActiveRecord::Migration[7.2]
  def change
    create_table :memberships do |t|
      t.integer :user_id, null: false
      t.integer :tier, default: 0, null: false
      t.integer :status, default: 0, null: false
      t.datetime :started_at
      t.datetime :expires_at
      t.string :paystack_subscription_code
      t.string :paystack_customer_code
      t.decimal :monthly_fee, precision: 10, scale: 2, default: 0.0
      t.decimal :wings_discount, precision: 10, scale: 2, default: 27.0
      t.boolean :founding_member, default: false, null: false

      t.timestamps
    end

    add_index :memberships, :user_id, unique: true
    add_index :memberships, :status
    add_index :memberships, :tier
    add_index :memberships, :paystack_subscription_code, unique: true
  end
end