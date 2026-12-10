class DashboardController < ApplicationController
  def index
    tasks = current_user.accessible_tasks

    @total           = tasks.count
    @completed       = tasks.completed.count
    @pending         = @total - @completed
    @avg_progress    = tasks.average(:progress).to_f.round
    @completion_rate = @total.zero? ? 0 : (@completed * 100.0 / @total).round
    @overdue         = tasks.where.not(status: :completed).where("due_date < ?", Date.current).count

    @upcoming = tasks.where.not(status: :completed)
                     .order(Arel.sql("due_date ASC NULLS LAST"))
                     .limit(4)
    @recent = Activity.visible_to(current_user).includes(:user).recent.limit(5)

    created  = tasks.where(created_at: Time.current.all_year).pluck(:created_at).map(&:month).tally
    @monthly = (1..12).map { |m| created.fetch(m, 0) }
    @month = begin
      Date.strptime(params[:month].to_s, "%Y-%m")
    rescue ArgumentError
      Date.current
    end.beginning_of_month

    range = @month.beginning_of_week(:sunday)..@month.end_of_month.end_of_week(:sunday)
    @calendar_days = range.to_a

    @tasks_by_day = tasks.where(due_date: range)
                        .where.not(status: :completed)
                        .group_by(&:due_date)
  end
end
