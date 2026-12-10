class CreateTaskMemberships < ActiveRecord::Migration[8.1]
  def change
    create_table :task_memberships do |t|
      t.references :task, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
    add_index :task_memberships, [ :task_id, :user_id ], unique: true
  end
end
