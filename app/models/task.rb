class Task < ApplicationRecord
  belongs_to :user

  enum :status, { todo: 0, in_progress: 1, completed: 2 }, default: :todo
  enum :priority, { low: 0, normal: 1, high: 2 }, default: :normal

  validates :title, presence: true
  validates :progress, numericality: { in: 0..100 }, allow_nil: true

  before_save :sync_progress_with_status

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
end
