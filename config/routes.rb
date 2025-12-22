Rails.application.routes.draw do
  # Event routes
  resources :events

  get "auth/login"
  get "auth/register"
  root "page#home"
  get "about", to: "page#about"
  get "contact", to: "page#contact"

  # Authentication routes
  get "login", to: "auth#login"
  get "register", to: "auth#register"
  post "register", to: "auth#create"
  post "login", to: "auth#authenticate"
  put "change-password", to: "auth#change_password", as: :change_password
  delete "logout", to: "auth#logout", as: :logout

  get "profile", to: "page#profile"
  get "profile/edit", to: "page#edit_profile", as: :edit_profile
  get "profile/edit-password", to: "page#edit_password", as: :edit_password

  # get "admin", to: "admin_page#index", as: :
  # get "admin/events", to: "admin_page#events", as: :admin_events
  # get "admin/registrations", to: "admin_page#registration", as: :admin_registrations
  # get "admin/events/:id", to: "admin_page#event_details", as: :admin_event

  # ADMIN ROUTES
  scope :admin do
    # Dashboard
    get "dashboard", to: "admin_page#index", as: :admin_dashboard

    # Events management
    get "events", to: "admin_page#events", as: :admin_events
    get "events/manage", to: "admin_page#manage_events", as: :admin_manage_events
    post "events/bulk_action", to: "admin_page#bulk_action_events", as: :admin_bulk_action_events
    get "events/:id", to: "admin_page#event_details", as: :admin_event_details
    post "events/bulk_delete", to: "admin_page#bulk_delete_events", as: :admin_bulk_delete_events
    delete "events/:id", to: "admin_page#delete_event", as: :admin_delete_event
    # Registrations management
    get "registrations", to: "admin_page#registrations", as: :admin_registrations
    get "registrations/export", to: "admin_page#export_registrations", as: :admin_export_registrations
    post "registrations/bulk_delete", to: "admin_page#bulk_delete_registrations", as: :admin_bulk_delete_registrations
    get "registrations/:id/edit", to: "admin_page#edit_registration", as: :admin_edit_registration
    patch "registrations/:id", to: "admin_page#update_registration", as: :admin_update_registration
    delete "registrations/:id", to: "admin_page#delete_registration", as: :admin_delete_registration
  end


  # Registration routes
  post "events/:id/register", to: "events#create_registration", as: :event_registration_participant
  get "events/:event_id/registrations/:id/edit", to: "events#edit_registration", as: :edit_event_registration
  put "events/:event_id/registrations/:id", to: "events#update_registration", as: :update_event_registration
  delete "events/:event_id/registrations/:id", to: "events#delete_registration", as: :delete_event_registration
end
