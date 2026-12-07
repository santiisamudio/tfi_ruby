class AddLeaderboardBestStreakToPlayers < ActiveRecord::Migration[8.1]
  def change
    add_column :players, :leaderboard_current_streak, :integer, default: 0, null: false
    add_column :players, :leaderboard_best_streak, :integer, default: 0, null: false
    add_column :players, :leaderboard_last_streak_on, :date
  end
end
