class CreateClassSchedules < ActiveRecord::Migration[8.1]
  def change
    create_table :class_schedules do |t|
      t.references :user, null: false, foreign_key: { on_delete: :cascade }
      t.datetime :start_time, null: false
      t.datetime :end_time, null: false

      t.timestamps
    end

    add_index :class_schedules, [ :user_id, :start_time, :end_time ], name: "index_class_schedules_on_user_and_times"
    add_index :class_schedules, [ :start_time, :end_time ], name: "index_class_schedules_on_times"
  end
end
