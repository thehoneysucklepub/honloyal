class CreateRewards < ActiveRecord::Migration[7.2]
  def change
    create_table :rewards do |t|
      t.string :name, null: false
      t.string :description
      t.integer :points_required, null: false
      t.boolean :is_active, default: true, null: false
      t.integer :reward_type, default: 0, null: false
      t.integer :stock_limit

      t.timestamps
    end

    add_index :rewards, :name, unique: true
    add_index :rewards, :is_active
    add_index :rewards, :points_required
  end
end