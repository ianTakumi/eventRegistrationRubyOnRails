class User < ApplicationRecord
  has_secure_password

  validates :first_name, :last_name, :email, presence: true
  validates :email, uniqueness: true
  validates :password, length: { minimum: 6 }, if: -> { new_record? || !password.nil? }

  # Optional: Add email format validation
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }

  # Add these associations for Registration
  has_many :registrations, foreign_key: "user_id", dependent: :destroy
  has_many :events, through: :registrations

  # Add scope for user management
  scope :with_registrations, -> { joins(:registrations).distinct }
  scope :attended_events, -> { joins(:registrations).where(registrations: { attended: true }).distinct }

  # Callbacks
  before_save :downcase_email

  # Instance methods for Registration functionality

  # Check if user is registered for a specific event
  def registered_for?(event)
    registrations.exists?(event_id: event.id)
  end

  # Get registration for a specific event
  def registration_for(event)
    registrations.find_by(event_id: event.id)
  end

  # Register for an event
  def register_for(event, role: "attendee")
    return false if registered_for?(event)

    Registration.create(
      user_id: self.id,
      event_id: event.id,
      role: role
    )
  end

  # Unregister from an event
  def unregister_from(event)
    registration = registration_for(event)
    registration&.destroy
  end

  # Get upcoming events user is registered for
  def upcoming_events
    events.where("date >= ?", Date.current).order(date: :asc)
  end

  # Get past events user attended
  def past_events
    events.where("date < ?", Date.current).order(date: :desc)
  end

  # Get events where user attended
  def attended_events
    events.joins(:registrations).where(registrations: { attended: true }).distinct
  end

  # Statistics
  def registered_events_count
    registrations.count
  end

  def upcoming_events_count
    upcoming_events.count
  end

  def attended_events_count
    registrations.where(attended: true).count
  end

  # Check user's role in an event
  def role_in(event)
    registration = registration_for(event)
    registration&.role
  end

  # Check if user is organizer for an event
  def organizer_for?(event)
    role_in(event) == "organizer"
  end

  # Check if user attended a specific event
  def attended_event?(event)
    registration = registration_for(event)
    registration&.attended || false
  end

  # Mark attendance for an event
  def mark_attendance_for(event)
    registration = registration_for(event)
    registration&.mark_as_attended!
  end

  # Full name helper
  def full_name
    "#{first_name} #{last_name}"
  end

  private

  def downcase_email
    self.email = email.downcase if email.present?
  end
end
