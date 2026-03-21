class CreateRedemptions < ActiveRecord::Migration[7.2]
  def change
    create_table :redemptions do |t|
      t.integer :user_id, null: false
      t.integer :reward_id, null: false
      t.integer :branch_id, null: false
      t.integer :points_spent, null: false
      t.integer :status, default: 0, null: false
      t.integer :redeemed_by
      t.datetime :redeemed_at
      t.string :reference

      t.timestamps
    end

    add_index :redemptions, :user_id
    add_index :redemptions, :reward_id
    add_index :redemptions, :branch_id
    add_index :redemptions, :status
    add_index :redemptions, :reference, unique: true
  end
end