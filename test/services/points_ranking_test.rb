require "test_helper"

class PointsRankingTest < ActiveSupport::TestCase
  def create_won_game(player:, cryptic:, points:, finished_at:)
    player.games.create!(
      cryptic: cryptic,
      status: "won",
      started_at: finished_at - 60,
      finished_at: finished_at,
      points: points,
      attempts_count: 1,
      hints_count: 0
    )
  end

  test "excludes games finished before leaderboard reset" do
    player = players(:pedrito)
    cryptic = cryptics(:mate)

    create_won_game(
      player: player,
      cryptic: cryptic,
      points: 100,
      finished_at: 2.days.ago
    )

    AppSetting.first.update!(leaderboard_reset_at: 1.day.ago)

    ranking = PointsRanking.call(week: false, difficulty: nil)

    assert_not_includes ranking.map(&:player), player
  end

  test "includes games finished after leaderboard reset" do
    player = players(:pedrito)

    AppSetting.first.update!(leaderboard_reset_at: 1.day.ago)

    create_won_game(
      player: player,
      cryptic: cryptics(:mate),
      points: 100,
      finished_at: Time.current
    )

    ranking = PointsRanking.call(week: false, difficulty: nil)

    score = ranking.find { |item| item.player == player }

    assert_not_nil score
    assert_equal 100, score.points
  end

  test "filters ranking by difficulty" do
    player = players(:pedrito)

    AppSetting.first.update!(leaderboard_reset_at: 1.day.ago)

    create_won_game(
      player: player,
      cryptic: cryptics(:mate),
      points: 100,
      finished_at: Time.current
    )

    ranking = PointsRanking.call(week: false, difficulty: "facil")

    assert_includes ranking.map(&:player), player
  end
end
