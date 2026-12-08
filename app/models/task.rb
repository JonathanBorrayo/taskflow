class Task < ApplicationRecord
  belongs_to :user

  enum :status, { todo: 0, in_progress: 1, completed: 2 }, default: :todo
  enum :priority, { low: 0, normal: 1, high: 2 }, default: :normal

  validates :title, presence: true
  validates :progress, numericality: { in: 0..100 }, allow_nil: true
end
