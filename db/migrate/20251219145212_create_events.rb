  class CreateEvents < ActiveRecord::Migration[8.1]
    def change
      create_table :events do |t|
        t.string :name, null: false, index: true
        t.date :date, null: false
        t.text :description, null: false

        t.timestamps
      end
    end
  end
