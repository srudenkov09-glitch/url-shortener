require "sidekiq/web"

Rails.application.routes.draw do
  devise_for :users,
             path: "api/v1/auth",
             path_names: { sign_in: "login", sign_out: "logout", registration: "register" },
             controllers: {
               sessions: "api/v1/auth/sessions",
               registrations: "api/v1/auth/registrations"
             }

  namespace :api do
    namespace :v1 do
      resources :links, only: %i[index show create update destroy] do
        member do
          get :stats
        end
      end
    end
  end

  mount Sidekiq::Web => "/sidekiq"

  get "up" => "rails/health#show", as: :rails_health_check

  get "/:code", to: "redirects#show", constraints: { code: /[A-Za-z0-9]+/ }, as: :short_link
end
