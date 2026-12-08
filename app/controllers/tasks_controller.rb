class TasksController < ApplicationController
  before_action :set_task, only: %i[edit update destroy complete]

  def index
    @tasks       = current_user.tasks.order(due_date: :asc, created_at: :desc)
    @tasks       = @tasks.where(category: params[:category]) if params[:category].present?
    @todo        = @tasks.todo
    @in_progress = @tasks.in_progress
    @completed   = @tasks.completed
  end

  def new
    @task = current_user.tasks.new
  end

  def create
    @task = current_user.tasks.new(task_params)

    if @task.save
      redirect_to tasks_path, notice: "Tarea creada correctamente."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @task.update(task_params)
      redirect_to tasks_path, notice: "Tarea actualizada correctamente."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @task.destroy
    redirect_to tasks_path, notice: "Tarea eliminada.", status: :see_other
  end

  def complete
    @task.update(status: :completed, progress: 100)
    redirect_to tasks_path, notice: "Tarea completada.", status: :see_other
  end

  private

  def set_task
    @task = current_user.tasks.find(params[:id])
  end

  def task_params
    params.require(:task).permit(:title, :description, :category, :due_date, :priority, :status, :progress)
  end
end
