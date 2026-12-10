class CreateInvitations < ActiveRecord::Migration[8.1]
  def change
    create_table :invitations do |t|
      t.references :task, null: false, foreign_key: true
      t.references :inviter, null: false, foreign_key: { to_table: :users }
      t.string :email, null: false

      t.timestamps
    end
    add_index :invitations, [ :task_id, :email ], unique: true
    add_index :invitations, :email
  end
end
