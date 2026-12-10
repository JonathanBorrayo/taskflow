class TaskMembership < ApplicationRecord
  belongs_to :task
  belongs_to :user

  validates :user_id, uniqueness: { scope: :task_id, message: "ya colabora en esta tarea" }
  validate :user_is_not_owner

  private

  def user_is_not_owner
    errors.add(:base, "El dueño de la tarea ya tiene acceso") if task && user_id == task.user_id
  end
end
