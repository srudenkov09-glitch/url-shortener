Rails.application.routes.draw do
  devise_for :users, path: "api/v1/auth",
             path_names: { sign_in: "login", sign_out: "logout", registration: "register" }

  get "up" => "rails/health#show", as: :rails_health_check
end
