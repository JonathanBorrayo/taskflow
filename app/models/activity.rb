class Activity < ApplicationRecord
  belongs_to :user

  ACTIONS = %w[created updated completed moved deleted].freeze
  validates :action, inclusion: { in: ACTIONS }

  scope :recent, -> { order(created_at: :desc) }

  def description
    I18n.t("activities.#{action}", title: task_title)
  end
end
