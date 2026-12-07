require "test_helper"

class StreakUpdaterTest < ActiveSupport::TestCase
  test "solving the day after continues personal and leaderboard streaks" do
    player = players(:pedrito)

    assert_equal 4, StreakUpdater.call(player: player)
    player.reload

    assert_equal 5, player.best_streak
    assert_equal 4, player.leaderboard_current_streak
    assert_equal 5, player.leaderboard_best_streak
  end

  test "a missed day starts over and keeps the best personal streak" do
    player = players(:lucia)

    assert_equal 1, StreakUpdater.call(player: player)
    player.reload

    assert_equal 7, player.best_streak
    assert_equal 1, player.leaderboard_current_streak
    assert_equal 7, player.leaderboard_best_streak
  end

  test "does not count the same day twice" do
    player = players(:angela)

    assert_equal 4, StreakUpdater.call(player: player)
    player.reload

    assert_equal 4, player.current_streak
    assert_equal 4, player.leaderboard_current_streak
  end
end
