class AdminPageController < ApplicationController
  layout "admin"

    def index
      # TAMA: Event and registration stats lang
      @total_events = Event.count
      @total_registrations = Registration.count

      # Pwede rin mga ito:
      @upcoming_events = Event.where("date >= ?", Date.today).count
      @past_events = Event.where("date < ?", Date.today).count
      @registrations_today = Registration.where(created_at: Date.today.all_day).count

      # Recent for dashboard display
      @recent_events = Event.order(created_at: :desc).limit(5)
      @recent_registrations = Registration.includes(:event).order(created_at: :desc).limit(5)
    end

    def registration
    end

  def events
    @events = Event.all
  end

  def event_details
    @event = Event.find(params[:id])
  end
end
