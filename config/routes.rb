Rails.application.routes.draw do
  # Event routes
  resources :events do
    # Add this line for nested registrations
    resources :registrations, only: [ :create, :destroy ]
  end
  get "auth/login"
  get "auth/register"
  root "page#home"
  get "about", to: "page#about"
  get "contact", to: "page#contact"

  get "login", to: "auth#login"
  get "register", to: "auth#register"
  post "register", to: "auth#create"
  post "login", to: "auth#authenticate"
  delete "logout", to: "auth#logout"
  get "profile", to: "page#profile"
end
