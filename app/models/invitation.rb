class Invitation < ApplicationRecord
  belongs_to :task
  belongs_to :inviter, class_name: "User"

  normalizes :email, with: ->(email) { email.strip.downcase }
  validates :email, presence: true,
                    format: { with: URI::MailTo::EMAIL_REGEXP },
                    uniqueness: { scope: :task_id, message: "ya tiene una invitación pendiente" }

  # Convierte la invitación en acceso real una vez que existe la cuenta.
  def accept!(user)
    transaction do
      task.memberships.find_or_create_by!(user: user) unless task.user_id == user.id
      destroy!
    end
  end
end
