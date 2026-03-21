class CreateBranches < ActiveRecord::Migration[7.2]
  def change
    create_table :branches do |t|
      t.string :name, null: false
      t.string :address, null: false
      t.string :phone
      t.boolean :is_active, default: true, null: false

      t.timestamps
    end

    add_index :branches, :name, unique: true
  end
end