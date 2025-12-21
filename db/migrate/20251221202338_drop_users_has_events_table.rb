# db/migrate/[timestamp]_drop_users_has_events_table.rb
class DropUsersHasEventsTable < ActiveRecord::Migration[8.1]
  def up
    # Drop the table
    drop_table :users_has_events

    # Optional: Remove any foreign key constraints if they exist
    # remove_foreign_key :users_has_events, column: :user_id if foreign_key_exists?(:users_has_events, column: :user_id)
    # remove_foreign_key :users_has_events, column: :event_id if foreign_key_exists?(:users_has_events, column: :event_id)
  end

  def down
    # Recreate the table if needed for rollback
    create_table :users_has_events do |t|
      t.references :user, foreign_key: true
      t.references :event, foreign_key: true
      t.string :role
      t.boolean :attended, default: false
      t.timestamp :registered_at
      t.timestamps

      t.index [ :user_id, :event_id ], unique: true
    end
  end
end
