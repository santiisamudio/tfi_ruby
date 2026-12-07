class RemoveMultiplierFromScoreTypes < ActiveRecord::Migration[8.1]
  def change
    remove_column :score_types, :multiplier, :decimal, precision: 8, scale: 2, default: "1.0", null: false
  end
end
