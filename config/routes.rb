# config/routes.rb
Rails.application.routes.draw do
  devise_for :users

  resources :tasks, except: :show do
    member { patch :complete }
  end

  root "dashboard#index"
end
