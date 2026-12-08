class DashboardController < ApplicationController
  def index
    tasks = current_user.tasks

    @total           = tasks.count
    @completed       = tasks.completed.count
    @pending         = @total - @completed
    @avg_progress    = tasks.average(:progress).to_f.round
    @completion_rate = @total.zero? ? 0 : (@completed * 100.0 / @total).round
    @overdue         = tasks.where.not(status: :completed).where("due_date < ?", Date.current).count

    @upcoming = tasks.where.not(status: :completed)
                     .order(Arel.sql("due_date ASC NULLS LAST"))
                     .limit(4)
    @recent   = tasks.order(updated_at: :desc).limit(5)

    created  = tasks.where(created_at: Time.current.all_year).pluck(:created_at).map(&:month).tally
    @monthly = (1..12).map { |m| created.fetch(m, 0) }
  end
end
