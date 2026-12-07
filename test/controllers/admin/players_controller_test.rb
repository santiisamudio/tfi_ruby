require "test_helper"

class Admin::PlayersControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:one)
    @admin.update!(role: "admin", active: true)
    sign_in_as(@admin)
  end

  test "admin can access players index" do
    get admin_players_url
    assert_response :success
  end

  test "admin can reset leaderboard" do
    player = players(:pedrito)
    player.update!(
      score: 100,
      leaderboard_current_streak: 4,
      leaderboard_best_streak: 6,
      current_streak: 3,
      best_streak: 5
    )

    patch reset_leaderboard_admin_players_url

    assert_redirected_to admin_players_url
    assert_equal 0, player.reload.score
    assert_equal 0, player.leaderboard_current_streak
    assert_equal 0, player.leaderboard_best_streak
    assert_equal 3, player.current_streak
    assert_equal 5, player.best_streak
  end

  test "editor cannot reset leaderboard" do
    editor = users(:two)
    editor.update!(role: "editor", active: true)
    sign_out
    sign_in_as(editor)

    patch reset_leaderboard_admin_players_url

    assert_redirected_to admin_root_url
  end
end
