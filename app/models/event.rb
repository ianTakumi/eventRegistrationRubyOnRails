class Event < ApplicationRecord
  # Validations
  validates :name, :date, :location, :description, presence: true
  validates :name, uniqueness: { case_sensitive: false }
  validates :description, length: { minimum: 5, maximum: 2000 }

  # Date validation
  validate :date_cannot_be_in_past, on: :create
  validate :date_cannot_be_changed_to_past, on: :update

  # Associations
  belongs_to :user, optional: true  # Event owner/creator
  has_many :registrations, dependent: :destroy  # Attendees

  # Remove event_organizers if you're not using it anymore
  # has_many :event_organizers, foreign_key: "event_id", dependent: :destroy

  # Scopes
  scope :upcoming, -> { where("date >= ?", Date.current).order(date: :asc) }
  scope :past, -> { where("date < ?", Date.current).order(date: :desc) }

  # Instance methods
  def attendees_count
    registrations.count
  end

  def closed?
    date.present? && date < Date.current
  end

  # Format description for display
  def formatted_description
    description.gsub("\n", "<br>").html_safe
  end

  # Check if user is the event owner
  def organizer?(user)
    return false unless user
    user_id == user.id  # Simple check - user owns the event
  end

  # Alias for backward compatibility
  alias_method :owner?, :organizer?

  private

  def date_cannot_be_in_past
    if date.present? && date < Date.current
      errors.add(:date, "cannot be in the past")
    end
  end

  def date_cannot_be_changed_to_past
    if date.present? && date < Date.current && date_changed?
      errors.add(:date, "cannot be changed to a past date")
    end
  end
end
