module ApplicationHelper
  def nav_link(label, path)
    base  = "block px-3 py-2 rounded-lg text-sm transition "
    active = current_page?(path) && (path.include?("?") || params[:scope].blank?)
    state = active ? "bg-white/10 text-white font-medium" : "text-slate-300 hover:bg-white/5"
    link_to label, path, class: base + state
  end

  def sidebar_categories
    return [] unless user_signed_in?
    current_user.accessible_tasks.where.not(category: [ nil, "" ]).distinct.order(:category).pluck(:category).first(6)
  end
end
