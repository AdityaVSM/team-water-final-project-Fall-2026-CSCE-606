class AddDedupeKeyToNotifications < ActiveRecord::Migration[8.1]
  def change
    add_column :notifications, :dedupe_key, :string
    add_index :notifications, :dedupe_key, unique: true
  end
end
