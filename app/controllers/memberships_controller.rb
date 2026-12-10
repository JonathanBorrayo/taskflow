class MembershipsController < ApplicationController
  include TaskScoped
  before_action :require_owner!, only: :create

  def create
    record = @task.invite(params[:email], by: current_user)

    if record.persisted?
      InvitationMailer.with(task: @task, inviter: current_user, email: params[:email].to_s.strip.downcase,
                            registered: record.is_a?(TaskMembership)).invited.deliver_later
      notice = record.is_a?(TaskMembership) ? "Colaborador añadido." : "Invitación enviada. Tendrá acceso al registrarse con ese correo."
      redirect_to task_path(@task), notice: notice
    else
      redirect_to task_path(@task), alert: record.errors.full_messages.to_sentence
    end
  end

  # El dueño puede quitar a cualquiera; un colaborador puede salirse.
  def destroy
    membership = @task.memberships.find(params[:id])

    if @task.owned_by?(current_user)
      membership.destroy
      redirect_to task_path(@task), notice: "Colaborador eliminado.", status: :see_other
    elsif membership.user == current_user
      membership.destroy
      redirect_to tasks_path, notice: "Ya no colaboras en «#{@task.title}».", status: :see_other
    else
      redirect_to task_path(@task), alert: "Solo el dueño puede quitar colaboradores.", status: :see_other
    end
  end
end
