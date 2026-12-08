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
  def calendar_day_class(day, month, tasks)
  base = "relative mx-auto grid place-items-center w-9 h-9 rounded-full text-sm "
  return base + "text-gray-300" if day.month != month.month

    if tasks.present?
      top = tasks.map(&:priority).include?("high") ? "high" : (tasks.map(&:priority).include?("normal") ? "normal" : "low")
      color = { "high" => "bg-red-500", "normal" => "bg-blue-600", "low" => "bg-green-500" }[top]
      base + "#{color} text-white font-medium"
    elsif day == Date.current
      base + "border-2 border-blue-600 text-blue-600 font-medium"
    else
      base + "text-gray-700"
    end
  end
end
