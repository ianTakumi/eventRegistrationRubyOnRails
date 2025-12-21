class EventsController < ApplicationController
  def index
    @events = Event.all.includes(:registrations).order(date: :asc)

    # Calculate statistics for the view
    @upcoming_events_count = @events.select { |e| e.date.present? && e.date >= Time.current }.count
    @total_attendees = @events.sum { |e| e.registrations.count }
  end

def show
  @event = Event.find(params[:id])
  @registrations = @event.registrations
  @registration = Registration.new  # This is crucial for the form
end

  def new
    @event = Event.new
  end

  def edit
    @event = Event.find(params[:id])
  end

def create
  @event = Event.new(event_params)

  # Debugging - add this
  puts "DEBUG: current_user = #{current_user.inspect}"
  puts "DEBUG: current_user.id = #{current_user&.id}"

  @event.user_id = current_user.id if current_user  # Set the owner

  puts "DEBUG: event.user_id before save = #{@event.user_id}"

  if @event.save
    puts "DEBUG: event saved! user_id = #{@event.user_id}"
    flash[:success] = "Event '#{@event.name}' was successfully created!"
    redirect_to events_path
  else
    puts "DEBUG: event NOT saved. errors: #{@event.errors.full_messages}"
    flash.now[:error] = "There was an error creating the event."
    render :new, status: :unprocessable_entity
  end
end
  def update
    @event = Event.find(params[:id])

    if @event.update(event_params)
      flash[:success] = "Event '#{@event.name}' was successfully updated!"
      redirect_to @event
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

  def create_registration
    @event = Event.find(params[:id])
    @registration = @event.registrations.new(registration_params)

    if @registration.save
      flash[:success] = "Successfully registered for the event!"
      redirect_to @event
    else
      flash.now[:error] = "Registration failed: #{@registration.errors.full_messages.to_sentence}"
      render :show, status: :unprocessable_entity
    end
  end

  def edit_registration
    @event = Event.find(params[:event_id])
    @registration = @event.registrations.find(params[:id])
  end

  def update_registration
    @event = Event.find(params[:event_id])
    @registration = @event.registrations.find(params[:id])

    if @registration.update(registration_params)
      flash[:success] = "Registration updated successfully!"
      redirect_to @event
    else
      flash.now[:error] = "Failed to update registration: #{@registration.errors.full_messages.to_sentence}"
      render :edit_registration, status: :unprocessable_entity
    end
  end

  def delete_registration
    @event = Event.find(params[:event_id])
    @registration = @event.registrations.find(params[:id])

    if @registration.destroy
      flash[:success] = "Registration deleted successfully!"
    else
      flash[:error] = "Failed to delete registration: #{@registration.errors.full_messages.to_sentence}"
    end

    redirect_to @event
  end

  private

  def event_params
    params.require(:event).permit(:name, :date, :location, :description, :user_id)
  end

  def registration_params
    params.require(:registration).permit(:attendee_name, :attendee_email)
  end
end
