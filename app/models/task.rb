class Task < ApplicationRecord
  belongs_to :user

  enum :status, { todo: 0, in_progress: 1, completed: 2 }, default: :todo
  enum :priority, { low: 0, normal: 1, high: 2 }, default: :normal

  validates :title, presence: true
  validates :progress, numericality: { in: 0..100 }, allow_nil: true

  before_save :sync_progress_with_status
  after_create  -> { log_activity("created") }
  after_update  :log_update
  after_destroy -> { log_activity("deleted") }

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

  def log_activity(action)
    user.activities.create!(action: action, task_title: title, task_category: category)
  end
end
