# db/migrate/[timestamp]_remove_unnecessary_columns_from_users_has_events.rb
class RemoveUnnecessaryColumnsFromUsersHasEvents < ActiveRecord::Migration[8.1]
  def change
    # Remove the unnecessary columns
    remove_column :users_has_events, :role, :string
    remove_column :users_has_events, :attended, :boolean
    remove_column :users_has_events, :registered_at, :timestamp

    # Optional: Rename table to 'registrations' if you want
    # rename_table :users_has_events, :registrations
  end
end
