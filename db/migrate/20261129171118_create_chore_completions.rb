class CreateChoreCompletions < ActiveRecord::Migration[8.1]
  def change
    create_table :chore_completions do |t|
      t.references :chore, null: false, foreign_key: true
      t.references :completed_by, null: false,
                   foreign_key: { to_table: :users }
      t.date :occurrence_on, null: false
      t.datetime :completed_at, null: false

      t.timestamps
    end

    add_index :chore_completions,
              [ :chore_id, :occurrence_on ],
              unique: true,
              name: "index_chore_completions_unique_occurrence"
  end
end
