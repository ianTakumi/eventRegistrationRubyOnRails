# db/migrate/[timestamp]_add_user_id_to_events.rb
class AddUserIdToEvents < ActiveRecord::Migration[8.1]
  def change
    add_reference :events, :user, foreign_key: true
  end
end
