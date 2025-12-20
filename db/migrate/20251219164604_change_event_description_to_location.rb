# db/migrate/[timestamp]_change_event_description_to_location.rb
class ChangeEventDescriptionToLocation < ActiveRecord::Migration[8.1]
  def change
    # Remove description column
    remove_column :events, :description, :text

    # Add location column as text (if it doesn't exist)
    add_column :events, :location, :text unless column_exists?(:events, :location)
  end
end
