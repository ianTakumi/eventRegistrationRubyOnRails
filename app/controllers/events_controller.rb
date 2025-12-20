class EventsController < ApplicationController
  def index
    @events = Event.all.includes(:registrations).order(date: :asc)

    # Calculate statistics for the view
    @upcoming_events_count = @events.select { |e| e.date.present? && e.date >= Time.current }.count
    @total_attendees = @events.sum { |e| e.registrations.count }
  end

 def show
    @event = Event.find(params[:id])
    @registrations = @event.registrations.includes(:user)

    # Check if current_user exists and has registration for this event
    if current_user
      # Use find_by para hindi mag-error kapag wala
      @registration = Registration.find_by(user_id: current_user.id, event_id: @event.id)
    else
      @registration = nil
    end
  end

  def new
    @event = Event.new
  end

  def edit
    @event = Event.find(params[:id])  # ⬅️ IMPORTANT!
  end

  def create
    @event = Event.new(event_params)

    if @event.save
      Registration.create(user_id: current_user.id, event_id: @event.id, role: "organizer") if current_user
      flash[:success] = "Event '#{@event.name}' was successfully created!"
      redirect_to events_path  # ⬅️ Better: go to show page
    else
      flash.now[:error] = "There was an error creating the event."
      render :new
    end
  end

  def update
    @event = Event.find(params[:id])

    if @event.update(event_params)
      flash[:success] = "Event '#{@event.name}' was successfully updated!"
      redirect_to @event  # ⬅️ Better: go to show page
    else
      flash.now[:error] = "There was an error updating the event."
      render :edit
    end
  end

  def destroy
    @event = Event.find(params[:id])

    if @event.destroy
      flash[:success] = "Event '#{@event.name}' was successfully deleted!"
    else
      flash[:error] = "Failed to delete event: #{@event.errors.full_messages.to_sentence}"
    end

    redirect_to events_path
  end

  private

  def event_params
    params.require(:event).permit(:name, :date, :location)
  end
end
