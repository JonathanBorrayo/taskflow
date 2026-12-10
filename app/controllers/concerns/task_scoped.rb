# Para controladores anidados bajo /tasks/:task_id.
# Solo encuentra tareas a las que el usuario actual tiene acceso.
module TaskScoped
  extend ActiveSupport::Concern

  included do
    before_action :set_task
  end

  private

  def set_task
    @task = current_user.accessible_tasks.find(params[:task_id])
  end

  def require_owner!
    redirect_to task_path(@task), alert: "Solo el dueño de la tarea puede hacer eso." unless @task.owned_by?(current_user)
  end
end
