# db/migrate/[timestamp]_create_users_has_events.rb
class CreateUsersHasEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :users_has_events do |t|
      t.references :user, null: false, foreign_key: true
      t.references :event, null: false, foreign_key: true

      # Additional columns you might want
      t.string :role, default: 'attendee' # attendee, organizer, speaker, etc.
      t.boolean :attended, default: false
      t.datetime :registered_at

      t.timestamps
    end

    # Add unique constraint to prevent duplicate registrations
    add_index :users_has_events, [ :user_id, :event_id ], unique: true

    # Add index for role-based queries
    add_index :users_has_events, :role

    # Add index for attendance queries
    add_index :users_has_events, :attended
  end
end
