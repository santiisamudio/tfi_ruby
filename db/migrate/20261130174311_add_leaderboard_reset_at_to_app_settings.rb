class AddLeaderboardResetAtToAppSettings < ActiveRecord::Migration[8.1]
  def change
    add_column :app_settings, :leaderboard_reset_at, :datetime
  end
end
