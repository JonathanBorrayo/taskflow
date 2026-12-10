class Comment < ApplicationRecord
  belongs_to :task, touch: true
  belongs_to :user

  validates :body, presence: true

  scope :chronological, -> { order(:created_at) }

  after_create_commit -> { task.log_activity("commented", actor: user) }
end
