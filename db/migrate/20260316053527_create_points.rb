class CreatePoints < ActiveRecord::Migration[7.2]
  def change
    create_table :points do |t|
      t.integer :user_id, null: false
      t.integer :branch_id, null: false
      t.integer :points, null: false, default: 0
      t.integer :transaction_type, null: false, default: 0
      t.string :description
      t.string :reference
      t.integer :awarded_by
      t.decimal :spend_amount, precision: 10, scale: 2

      t.timestamps
    end

    add_index :points, :user_id
    add_index :points, :branch_id
    add_index :points, :transaction_type
    add_index :points, :reference, unique: true
    add_index :points, :awarded_by
  end
end