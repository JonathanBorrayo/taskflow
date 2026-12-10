class Task < ApplicationRecord
  belongs_to :user
  has_many :memberships, class_name: "TaskMembership", dependent: :destroy
  has_many :collaborators, through: :memberships, source: :user
  has_many :invitations, dependent: :destroy
  has_many :comments, dependent: :destroy
  has_many :activities, dependent: :nullify

  enum :status, { todo: 0, in_progress: 1, completed: 2 }, default: :todo
  enum :priority, { low: 0, normal: 1, high: 2 }, default: :normal

  validates :title, presence: true
  validates :progress, numericality: { in: 0..100 }, allow_nil: true

  before_save :sync_progress_with_status
  after_create  -> { log_activity("created") }
  after_update  :log_update
  after_destroy -> { log_activity("deleted", task: nil) }

  scope :accessible_by, ->(user) {
    where(user: user).or(where(id: TaskMembership.where(user: user).select(:task_id)))
  }

  def self.priority_options
    priorities.keys.map { |key| [ I18n.t("tasks.priorities.#{key}"), key ] }
  end

  def self.status_options
    statuses.keys.map { |key| [ I18n.t("tasks.statuses.#{key}"), key ] }
  end

  def priority_label
    I18n.t("tasks.priorities.#{priority}")
  end

  def status_label
    I18n.t("tasks.statuses.#{status}")
  end

  def owned_by?(someone)
    user_id == someone&.id
  end

  # Dueño primero, luego colaboradores.
  def participants
    [ user, *collaborators.order(:name, :email) ]
  end

  # Invita por correo: si la cuenta existe da acceso inmediato,
  # si no deja una invitación pendiente. Devuelve el registro creado.
  def invite(email, by:)
    email = email.to_s.strip.downcase
    invitee = User.find_by(email: email)

    record = if invitee
      memberships.create(user: invitee)
    else
      invitations.create(email: email, inviter: by)
    end
    log_activity("shared", actor: by) if record.persisted?
    record
  end

  # Quien realiza la acción es el usuario de la petición actual
  # (puede ser un colaborador), no necesariamente el dueño.
  def log_activity(action, actor: nil, task: self)
    actor ||= Current.user || user
    actor.activities.create!(action: action, task: task, task_title: title, task_category: category)
  end

  private

  def sync_progress_with_status
    self.progress = 100 if completed?
  end

  def log_update
    if saved_change_to_status?
      log_activity(completed? ? "completed" : "moved")
    elsif saved_changes.except("updated_at", "progress").any?
      log_activity("updated")
    end
  end
end
