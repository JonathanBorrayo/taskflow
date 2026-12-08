class CreateActivities < ActiveRecord::Migration[8.1]
  def change
    create_table :activities do |t|
      t.references :user, null: false, foreign_key: true
      t.string :action
      t.string :task_title
      t.string :task_category

      t.timestamps
    end
  end
end
