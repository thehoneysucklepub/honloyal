class AddPreferredBranchToUsers < ActiveRecord::Migration[7.2]
  def change
    add_column :users, :preferred_branch_id, :integer
  end
end
