class CreatePayments < ActiveRecord::Migration[7.2]
  def change
    create_table :payments do |t|
      t.integer :user_id, null: false
      t.decimal :amount, precision: 10, scale: 2, null: false
      t.string :currency, default: "GHS", null: false
      t.integer :status, default: 0, null: false
      t.integer :payment_type, default: 0, null: false
      t.string :paystack_reference
      t.string :paystack_transaction_id
      t.integer :branch_id
      t.text :metadata

      t.timestamps
    end

    add_index :payments, :user_id
    add_index :payments, :status
    add_index :payments, :payment_type
    add_index :payments, :paystack_reference, unique: true
    add_index :payments, :paystack_transaction_id, unique: true
    add_index :payments, :branch_id
  end
end