module DashboardHelper
  def activity_text(task)
    if task.completed?
      "Completaste «#{task.title}»"
    elsif task.updated_at - task.created_at < 1
      "Creaste «#{task.title}»"
    else
      "Actualizaste «#{task.title}»"
    end
  end
end
