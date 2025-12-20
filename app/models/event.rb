class Event < ApplicationRecord
  validates :name, :date, :location, presence: true
  validates :name, uniqueness: true

  # Correct associations - use foreign_key: "event_id" for registrations
  has_many :registrations, foreign_key: "event_id", dependent: :destroy
  has_many :users, through: :registrations

  # Scopes
  scope :upcoming, -> { where("date >= ?", Date.current).order(date: :asc) }
  scope :past, -> { where("date < ?", Date.current).order(date: :desc) }

  # Instance methods
  def registered_users_count
    registrations.count
  end

  def attended_count
    registrations.where(attended: true).count
  end

  def is_user_registered?(user)
    return false unless user
    registrations.exists?(user_id: user.id)
  end

  def closed?
        date.present? && date < Time.current
  end

  def registration_for(user)
    return nil unless user
    registrations.find_by(user_id: user.id)
  end

  def organizer?(user)
    registration = registration_for(user)
    registration&.role == "organizer"
  end
end
