# config/routes.rb
Rails.application.routes.draw do
  devise_for :users

  resources :tasks do
    member do
      patch :complete
      patch :move
    end
    resources :comments, only: %i[create destroy]
    resources :memberships, only: %i[create destroy]
    resources :invitations, only: :destroy
  end

  root "dashboard#index"
end
