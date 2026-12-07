class LeaderboardReset
  def self.call
    AppSetting.transaction do
      setting = AppSetting.first_or_create!
      reset_at = Time.current

      setting.update!(leaderboard_reset_at: reset_at)

      Player.update_all(
        score: 0,
        leaderboard_current_streak: 0,
        leaderboard_best_streak: 0,
        leaderboard_last_streak_on: nil,
        updated_at: reset_at
      )

      reset_at
    end
  end
end
