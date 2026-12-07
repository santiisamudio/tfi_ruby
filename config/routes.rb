Rails.application.routes.draw do
  root "home#index"
  namespace :admin do
    root "dashboard#index"
    resource :settings, only: %i[edit update]
    resources :score_types, only: [ :index ] do
      patch :update, on: :collection
    end

    resources :catalog_syncs, only: %i[index show create]
    resources :cryptics, only: [ :index ] do
      patch :activate, on: :member
      patch :deactivate, on: :member
    end

    resources :users, except: :destroy do
      patch :activate, on: :member
      patch :deactivate, on: :member
    end

    resources :players, only: [ :index ] do
      patch :block, on: :member
      patch :unblock, on: :member
      patch :reset_leaderboard, on: :collection
    end
  end

  resource :session
  resources :passwords, param: :token

  resource :player, only: %i[new create edit update destroy]
  resource :streak, only: :show
  resource :leaderboard, only: :show
  resources :chatbot_nodes, only: :show, path: "chatbot"

  resources :games, only: %i[create show], defaults: { format: :json } do
    post :daily, on: :collection
    member do
      post :start
      post :hint
      post :surrender
      post :attempt
      get :share
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
