# config/routes.rb
Rails.application.routes.draw do
  devise_for :users

  resources :tasks, except: :show do
    member do
      patch :complete
      patch :move
    end
  end

  root "dashboard#index"
end
