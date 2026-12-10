class AddTaskToActivities < ActiveRecord::Migration[8.1]
  def change
    add_reference :activities, :task, null: true, foreign_key: { on_delete: :nullify }
  end
end
