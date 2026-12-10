class CommentsController < ApplicationController
  include TaskScoped

  def create
    @comment = @task.comments.new(body: params.require(:comment)[:body], user: current_user)

    if @comment.save
      redirect_to task_path(@task, anchor: "bitacora"), notice: "Registro añadido."
    else
      redirect_to task_path(@task, anchor: "bitacora"), alert: "El registro no puede estar vacío."
    end
  end

  def destroy
    comment = @task.comments.find(params[:id])
    if comment.user == current_user || @task.owned_by?(current_user)
      comment.destroy
      redirect_to task_path(@task, anchor: "bitacora"), notice: "Registro eliminado.", status: :see_other
    else
      redirect_to task_path(@task), alert: "No puedes eliminar ese registro.", status: :see_other
    end
  end
end
