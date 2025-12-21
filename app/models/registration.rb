class Registration < ApplicationRecord
  # Tell Rails to use existing table
  self.table_name = "attendee_registrations"


  belongs_to :event

  # Simple validations
  validates :attendee_name, :attendee_email, presence: true

  # Hardcoded email format validation (no URI::MailTo dependency)
  validates :attendee_email,
            format: {
              with: /\A[\w+\-.]+@[a-z\d\-]+(\.[a-z\d\-]+)*\.[a-z]+\z/i,
              message: "must be a valid email address"
            },
            uniqueness: {
              scope: :event_id,
              message: "is already registered for this event"
            }

  # Scopes for admin searching
  scope :search_by_name, ->(name) { where("attendee_name ILIKE ?", "%#{name}%") }
  scope :search_by_email, ->(email) { where("attendee_email ILIKE ?", "%#{email}%") }
  scope :for_event, ->(event) { where(event_id: event.id) }

  # Format attendee info for display
  def display_info
    "#{attendee_name} <#{attendee_email}>"
  end
end
