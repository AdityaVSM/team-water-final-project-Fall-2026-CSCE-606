class CreateNotifications < ActiveRecord::Migration[8.1]
  def change
    create_table :notifications do |t|
      t.references :user, null: false, foreign_key: true
      t.references :household, null: false, foreign_key: true
      t.string :kind, null: false
      t.string :title, null: false
      t.text :message, null: false
      t.datetime :read_at

      t.timestamps
    end

    add_index :notifications, [ :user_id, :read_at, :created_at ],
              name: "index_notifications_on_user_read_and_created"
  end
end
