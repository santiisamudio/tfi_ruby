class ChangePointsDefaultOnScoreTypes < ActiveRecord::Migration[8.1]
  def change
    change_column_default :score_types, :points, from: 0, to: 100
  end
end
