class Activity < ApplicationRecord
  belongs_to :user
  belongs_to :task, optional: true

  ACTIONS = %w[created updated completed moved deleted commented shared].freeze
  validates :action, inclusion: { in: ACTIONS }

  scope :recent, -> { order(created_at: :desc) }

  # Actividad propia o de cualquier tarea a la que el usuario tiene acceso.
  scope :visible_to, ->(user) {
    where(user: user).or(where(task_id: user.accessible_tasks.select(:id)))
  }

  # Primera persona para lo que hizo quien mira; tercera persona para el resto.
  def description(viewer = nil)
    if viewer.nil? || viewer == user
      I18n.t("activities.#{action}", title: task_title)
    else
      I18n.t("activities.others.#{action}", actor: user.display_name, title: task_title)
    end
  end
end
