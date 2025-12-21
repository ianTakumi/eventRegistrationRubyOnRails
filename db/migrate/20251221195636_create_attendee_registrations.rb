# db/migrate/[timestamp]_create_attendee_registrations.rb
class CreateAttendeeRegistrations < ActiveRecord::Migration[8.1]
  def change
    create_table :attendee_registrations do |t|
      t.references :event, null: false, foreign_key: true

      # Attendee information (NOT user_id!)
      t.string :attendee_name, null: false
      t.string :attendee_email, null: false

      t.timestamps

      # Indexes for searching (for admin pages)
      t.index :attendee_email
      t.index :attendee_name
    end
  end
end
