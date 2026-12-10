class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
  has_many :tasks, dependent: :destroy
  has_many :activities, dependent: :destroy
  has_many :task_memberships, dependent: :destroy
  has_many :shared_tasks, through: :task_memberships, source: :task
  has_many :comments, dependent: :destroy
  has_many :sent_invitations, class_name: "Invitation", foreign_key: :inviter_id, dependent: :destroy

  after_create :accept_pending_invitations

  # Tareas propias más las que compartieron conmigo.
  def accessible_tasks
    Task.accessible_by(self)
  end

  def display_name
    name.presence || email.split("@").first
  end

  def initial
    display_name.first.upcase
  end

  private

  def accept_pending_invitations
    Invitation.where(email: email.downcase).find_each { |invitation| invitation.accept!(self) }
  end
end
