class InvitationMailer < ApplicationMailer
  def invited
    @task       = params[:task]
    @inviter    = params[:inviter]
    @registered = params[:registered]
    @url        = @registered ? task_url(@task) : new_user_registration_url

    mail to: params[:email], subject: "#{@inviter.display_name} te invitó a colaborar en «#{@task.title}»"
  end
end
