class Registration < ApplicationRecord
  self.table_name = "users_has_events"

  # Use standard associations (Rails will use user_id and event_id automatically)
  belongs_to :user
  belongs_to :event
  # Validations
  validates :user_id, presence: true
  validates :event_id, presence: true
  validates :user_id, uniqueness: { scope: :event_id, message: "is already registered for this event" }



  # Callbacks
  before_create :set_registered_at

  # Scopes
  scope :attended, -> { where(attended: true) }
  scope :not_attended, -> { where(attended: false) }
  scope :by_role, ->(role) { where(role: role) }

  # Instance methods
  def mark_as_attended!
    update!(attended: true)
  end

  def attendance_status
    attended? ? "Attended" : "Not Attended"
  end

  private

  def set_registered_at
    self.registered_at ||= Time.current
  end

  def belongs_to_user?(user)
    user_id == user&.id
  end
end
