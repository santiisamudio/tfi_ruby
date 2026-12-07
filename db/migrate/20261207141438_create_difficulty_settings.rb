class CreateDifficultySettings < ActiveRecord::Migration[8.1]
  def change
    create_table :difficulty_settings do |t|
      t.string :name, null: false
      t.decimal :multiplier, precision: 8, scale: 2, null: false

      t.timestamps
    end

    add_index :difficulty_settings, :name, unique: true
  end
end
