class AdminPageController < ApplicationController
  layout "admin"
  # before_action :require_admin

  def index
    # Event stats
    @total_events = Event.count
    @upcoming_events = Event.where("date >= ?", Date.today).count
    @past_events = Event.where("date < ?", Date.today).count

    # Registration stats
    @total_registrations = Registration.count
    @registrations_today = Registration.where(created_at: Date.today.all_day).count
    @unique_attendees = Registration.select(:attendee_email).distinct.count

    # Recent for dashboard display
    @recent_events = Event.order(created_at: :desc).limit(5)
    @recent_registrations = Registration.includes(:event).order(created_at: :desc).limit(5)
  end

  def events
    # Basic search without Ransack
    if params[:search].present?
      search_term = "%#{params[:search]}%"
      @events = Event.where("name ILIKE ? OR location ILIKE ? OR description ILIKE ?",
                           search_term, search_term, search_term)
                     .order(created_at: :desc)
    else
      @events = Event.all.order(created_at: :desc)
    end

    # Date filtering
    if params[:start_date].present?
      @events = @events.where("date >= ?", params[:start_date])
    end

    if params[:end_date].present?
      @events = @events.where("date <= ?", params[:end_date])
    end

    # Status filtering
    if params[:status] == "upcoming"
      @events = @events.where("date >= ?", Date.today)
    elsif params[:status] == "past"
      @events = @events.where("date < ?", Date.today)
    end

    # NO PAGINATION - limit to 100 records na lang
    @events = @events.limit(100)
  end

  def destroy
    @event = Event.find(params[:id])

    if @event.destroy
      flash[:success] = "Event '#{@event.name}' was successfully deleted!"
    else
      flash[:error] = "Failed to delete event: #{@event.errors.full_messages.to_sentence}"
    end

    redirect_to admin_events_path
  end

  def event_details
    @event = Event.find(params[:id])
    @registrations = @event.registrations.order(created_at: :desc)
  end

  def manage_events
    if params[:bulk_action].present? && params[:event_ids].present?
      case params[:bulk_action]
      when "delete"
        Event.where(id: params[:event_ids]).destroy_all
        flash[:success] = "Selected events deleted successfully"
      when "close"
        Event.where(id: params[:event_ids]).each do |event|
          event.update(status: "closed")
        end
        flash[:success] = "Selected events closed successfully"
      end
      redirect_to admin_events_path
    else
      @events = Event.all.order(created_at: :desc)

      # Simple search for manage events
      if params[:search].present?
        search_term = "%#{params[:search]}%"
        @events = @events.where("name ILIKE ? OR location ILIKE ?", search_term, search_term)
      end

      # NO PAGINATION - limit to 100 records
      @events = @events.limit(100)
    end
  end

  def registrations
    # Basic filtering without Ransack
    @registrations = Registration.includes(:event).order(created_at: :desc)

    # Filter by event
    if params[:event_id].present?
      @event = Event.find(params[:event_id])
      @registrations = @registrations.where(event_id: params[:event_id])
    end

    # Filter by attendee name or email
    if params[:search].present?
      search_term = "%#{params[:search]}%"
      @registrations = @registrations.where(
        "attendee_name ILIKE ? OR attendee_email ILIKE ?",
        search_term, search_term
      )
    end

    # Filter by date
    if params[:registration_date].present?
      date = Date.parse(params[:registration_date])
      @registrations = @registrations.where(
        "DATE(created_at) = ?", date
      )
    end

    # NO PAGINATION - limit to 200 records
    @registrations = @registrations.limit(200)
  end

  def bulk_delete_registrations
    if params[:registration_ids].present?
      Registration.where(id: params[:registration_ids]).destroy_all
      flash[:success] = "Selected registrations deleted successfully"
    end
    redirect_back fallback_location: admin_registrations_path
  end

  # Add bulk delete for events
  def bulk_delete_events
    if params[:event_ids].present?
      Event.where(id: params[:event_ids]).destroy_all
      flash[:success] = "Selected events deleted successfully"
    end
    redirect_back fallback_location: admin_events_path
  end

def export_registrations
  registrations = Registration.includes(:event).order(:event_id, :attendee_name)

  csv_string = "Event Name,Event Date,Attendee Name,Attendee Email,Registration Date\n"

  registrations.each do |reg|
    csv_string << [
      escape_csv_field(reg.event.name),
      reg.event.date.to_s,
      escape_csv_field(reg.attendee_name),
      escape_csv_field(reg.attendee_email),
      reg.created_at.strftime("%Y-%m-%d %H:%M:%S")
    ].join(",") + "\n"
  end

  send_data csv_string,
            filename: "event-registrations-#{Date.today}.csv",
            type: "text/csv"
end

  def edit_registration
    @registration = Registration.find(params[:id])
  end

  def update_registration
    @registration = Registration.find(params[:id])
    if @registration.update(registration_params)
      flash[:success] = "Registration updated successfully"
      redirect_to admin_registrations_path
    else
      render :edit_registration
    end
  end

  def delete_registration
    @registration = Registration.find(params[:id])
    @registration.destroy
    flash[:success] = "Registration deleted successfully"
    redirect_to admin_registrations_path
  end

  private

  def require_admin
    unless current_user && current_user.role == "admin"
      flash[:error] = "You are not authorized to access this page"
      redirect_to root_path
    end
  end

  def escape_csv_field(field)
    string = field.to_s
    string = string.gsub('"', '""')
    if string.include?(",") || string.include?("\n") || string.include?('"')
      '"' + string + '"'
    else
      string
    end
  end

  def registration_params
    params.require(:registration).permit(:attendee_name, :attendee_email)
  end
end
