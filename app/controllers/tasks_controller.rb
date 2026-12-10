class TasksController < ApplicationController
  before_action :set_task, only: %i[show edit update complete move]

  def index
    @tasks = current_user.accessible_tasks
                         .includes(:user, :collaborators)
                         .order(due_date: :asc, created_at: :desc)
    @tasks = @tasks.where(category: params[:category]) if params[:category].present?
    @tasks = @tasks.where(priority: params[:priority]) if Task.priorities.key?(params[:priority])
    @tasks = @tasks.where.not(user: current_user) if params[:scope] == "shared"

    if params[:q].present?
      term = "%#{Task.sanitize_sql_like(params[:q].strip)}%"
      @tasks = @tasks.where("title ILIKE :term OR description ILIKE :term", term: term)
    end

    @todo        = @tasks.todo
    @in_progress = @tasks.in_progress
    @completed   = @tasks.completed
  end

  def show
    @comments    = @task.comments.includes(:user).chronological
    @activities  = @task.activities.includes(:user).recent.limit(20)
    @memberships = @task.memberships.includes(:user)
    @invitations = @task.invitations.order(:created_at)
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

  # Solo el dueño puede eliminar la tarea.
  def destroy
    @task = current_user.tasks.find(params[:id])
    @task.destroy
    redirect_to tasks_path, notice: "Tarea eliminada.", status: :see_other
  end

  def complete
    @task.update(status: :completed, progress: 100)
    redirect_back_or_to tasks_path, notice: "Tarea completada.", status: :see_other
  end

  def move
    status = params[:status].to_s
    return head :unprocessable_entity unless Task.statuses.key?(status)

    attrs = { status: status }
    if status == "completed"
      attrs[:progress] = 100
    elsif @task.completed?
      attrs[:progress] = 0 # la sacas de Completadas: reinicia el progreso
    end

    @task.update!(attrs)
    head :no_content
  end

  private

  def set_task
    @task = current_user.accessible_tasks.find(params[:id])
  end

  def task_params
    params.require(:task).permit(:title, :description, :category, :due_date, :priority, :status, :progress)
  end
end
