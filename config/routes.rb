Rails.application.routes.draw do
  devise_for :users

  # Root route - timeline showing all tweets
  root "tweets#index"

  # Tweet routes
  resources :tweets, only: [:index, :create, :show, :destroy]

  # Settings routes
  get "settings", to: "settings#edit", as: :settings
  patch "settings", to: "settings#update"

  # Relationship routes (follow/unfollow)
  resources :relationships, only: [:create, :destroy]

  # Like routes
  resources :likes, only: [:create, :destroy]

  # Hashtag routes
  get "hashtags/:id", to: "hashtags#show", as: :hashtag

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # User profile routes (must be last to avoid conflicts with other routes)
  get ":username", to: "users#show", as: :user, constraints: { username: /[a-zA-Z0-9_]+/ }
  get ":username/followers", to: "users#followers", as: :followers_user, constraints: { username: /[a-zA-Z0-9_]+/ }
  get ":username/following", to: "users#following", as: :following_user, constraints: { username: /[a-zA-Z0-9_]+/ }
end
