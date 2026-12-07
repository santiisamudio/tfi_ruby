class AddChecksToDifficultySettings < ActiveRecord::Migration[8.1]
  def change
    add_check_constraint :difficulty_settings, "multiplier > 0 AND multiplier <= 5", name: "difficulty_settings_multiplier_range"
    add_check_constraint :difficulty_settings, "name IN ('facil', 'medio', 'avanzado')", name: "difficulty_settings_name_allowed"
  end
end
