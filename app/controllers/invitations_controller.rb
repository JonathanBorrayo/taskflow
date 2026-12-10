class InvitationsController < ApplicationController
  include TaskScoped
  before_action :require_owner!

  def destroy
    @task.invitations.find(params[:id]).destroy
    redirect_to task_path(@task), notice: "Invitación cancelada.", status: :see_other
  end
end
