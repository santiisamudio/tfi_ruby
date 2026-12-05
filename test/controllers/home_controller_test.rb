require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get root_url
    assert_response :success
    assert_select "a[href=?]", new_player_path, text: "Elegí un nombre para jugar"
    assert_select "form[action=?]", games_path, count: 0
  end

  test "a player can choose a difficulty without assigning a game on page load" do
    post player_url, params: { player: { name: "Crucigramista" } }

    assert_no_difference "Game.count" do
      get root_url
    end

    assert_response :success
    assert_select "form[action=?][method=post]", games_path do
      assert_select "select[name=difficulty][required]" do
        { "facil" => "Fácil", "medio" => "Medio", "avanzado" => "Avanzado" }.each do |value, label|
          assert_select "option[value=?]", value, text: label, count: 1
        end
      end
      assert_select "button[type=submit]", text: "Buscar críptico"
    end
    assert_select "[data-game-assignment-target=status][role=status]", text: ""
  end

  test "the start control and play area stay hidden until the player requests a game" do
    post player_url, params: { player: { name: "Crucigramista" } }

    get root_url

    assert_response :success
    assert_select "[data-game-assignment-start-url-value=?]", start_game_path("__game__") do
      assert_select "[data-game-assignment-target=pending][hidden]" do
        assert_select "button[type=button]", text: "Jugar"
      end
      assert_select "[data-game-assignment-target=play][hidden]" do
        assert_select "[data-game-assignment-target=clue]", text: ""
        assert_select "[data-game-assignment-target=enumeration]", text: ""
        assert_select "[role=timer]", text: ""
      end
    end
  end

  test "the answer form belongs to the play area and the result starts hidden and empty" do
    post player_url, params: { player: { name: "Crucigramista" } }

    get root_url

    assert_response :success
    assert_select "form[action=?] form", games_path, count: 0
    assert_select "[data-game-assignment-target=play][hidden]" do
      assert_select "form[action=?][method=post]", attempt_game_path("__game__") do
        assert_select "label[for=answer]", text: "Tu respuesta"
        assert_select "input#answer[name=answer][required]"
        assert_select "button[type=submit]", text: "Responder"
        assert_select "[role=status]", text: ""
      end
      assert_select "[data-game-assignment-target=result][hidden]" do
        assert_select "[data-game-assignment-target=answer]", text: ""
        assert_select "[data-game-assignment-target=explanation]", text: ""
      end
    end
  end

  test "a blocked player sees a link to their player page instead of the difficulty form" do
    post player_url, params: { player: { name: "Crucigramista" } }
    Player.find_by!(name: "Crucigramista").update!(blocked_at: Time.current)

    assert_no_difference "Game.count" do
      get root_url
    end

    assert_response :success
    assert_select "a[href=?]", edit_player_path, text: "Ir a mi jugador"
    assert_select "form[action=?]", games_path, count: 0
  end
end
