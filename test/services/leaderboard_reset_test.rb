require "test_helper"

class LeaderboardResetTest < ActiveSupport::TestCase
  test "resets leaderboard data but preserves personal streaks and players" do
    player = players(:pedrito)
    player.update!(
      score: 150,
      current_streak: 3,
      best_streak: 5,
      leaderboard_current_streak: 4,
      leaderboard_best_streak: 8,
      leaderboard_last_streak_on: Date.current
    )

    players_count = Player.count

    reset_at = LeaderboardReset.call

    player.reload

    assert_equal players_count, Player.count
    assert_equal 0, player.score
    assert_equal 0, player.leaderboard_current_streak
    assert_equal 0, player.leaderboard_best_streak
    assert_nil player.leaderboard_last_streak_on
    assert_equal 3, player.current_streak
    assert_equal 5, player.best_streak
    assert_equal Date.current.yesterday, player.last_streak_on
    assert_in_delta reset_at, AppSetting.first.leaderboard_reset_at, 0.001
  end
end
