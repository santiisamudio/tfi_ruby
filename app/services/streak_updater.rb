class StreakUpdater
  def self.call(player:, today: Date.current)
    new(player, today).call
  end

  def initialize(player, today = Date.current)
    @player = player
    @today = today
  end

  def call
    update_personal_streak
    update_leaderboard_streak
    @player.save!
    @player.current_streak
  end

  private

  def update_personal_streak
    return if @player.streak_counted_today?(@today)

    if @player.streak_alive?(@today)
      @player.current_streak += 1
    else
      @player.current_streak = 1
    end

    @player.best_streak = [ @player.best_streak, @player.current_streak ].max
    @player.last_streak_on = @today
  end

  def update_leaderboard_streak
    return if @player.leaderboard_last_streak_on == @today

    if @player.leaderboard_last_streak_on == @today.yesterday
      @player.leaderboard_current_streak += 1
    else
      @player.leaderboard_current_streak = 1
    end

    @player.leaderboard_best_streak = [
      @player.leaderboard_best_streak,
      @player.leaderboard_current_streak
    ].max

    @player.leaderboard_last_streak_on = @today
  end
end
