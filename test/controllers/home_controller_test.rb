require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get root_url
    assert_response :success
    assert_select "a[href=?]", new_player_path, text: "Elegí un nombre para jugar"
    assert_select "form[action=?]", games_path, count: 0
    assert_select "form[action=?]", daily_games_path, count: 0
    assert_select "[data-game-assignment-resume-url-value]", count: 0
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

  test "a player can request today's challenge without choosing a difficulty or assigning it on page load" do
    post player_url, params: { player: { name: "Crucigramista" } }

    assert_no_difference "Game.count" do
      get root_url
    end

    assert_response :success
    assert_select "form[action=?][method=post]", daily_games_path do
      assert_select "button[type=submit]", text: "Críptico del día"
      assert_select "p", text: "Si lo resolvés, vale el doble."
      assert_select "select[name=difficulty]", count: 0
    end
    assert_select "[data-game-assignment-target=dailyLabel][hidden]"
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
        assert_select "input#answer[name=answer][required]", count: 1
        assert_select "[data-controller=answer-cells]" do
          assert_select "[data-answer-cells-target=slots][hidden][aria-hidden=true]", text: ""
          assert_select "input[data-answer-cells-target=input][name=answer]", count: 1
        end
        assert_select "button[type=submit]", text: "Responder"
        assert_select "[data-game-assignment-target=answerStatus][role=status]", text: ""
      end
      assert_select "[data-game-assignment-target=result][hidden]" do
        assert_select "[data-game-assignment-target=answer]", text: ""
        assert_select "[data-game-assignment-target=explanation]", text: ""
        assert_select "[data-controller=game-share][data-game-share-url-value=?]", share_game_path("__game__") do
          assert_select "a[hidden]:not([href])[target='_blank'][rel='noopener noreferrer']", text: "Compartir en WhatsApp"
          assert_select "button[type=button][hidden]", text: "Reintentar"
        end
      end
    end
  end

  test "hint controls begin hidden inside the play area without revealing hint content" do
    post player_url, params: { player: { name: "Crucigramista" } }

    get root_url

    assert_response :success
    assert_select "[data-game-assignment-hint-url-value=?]", hint_game_path("__game__") do
      assert_select "[data-game-assignment-target=play][hidden]" do
        assert_select "[data-game-assignment-target=hintPanel][hidden]" do
          assert_select "button[type=button]", text: "Pedir pista", count: 1
          assert_select "ol li", count: 0
          assert_select "[role=status]", text: ""
        end
      end
    end
  end

  test "surrender offers a closed confirmation dialog only in the play area" do
    post player_url, params: { player: { name: "Crucigramista" } }

    get root_url

    assert_response :success
    assert_select "[data-game-assignment-surrender-url-value=?]", surrender_game_path("__game__") do
      assert_select "[data-game-assignment-target=play][hidden]" do
        assert_select "button[type=button]", text: "Rendirse", count: 1
        assert_select "dialog[open]", count: 0
        assert_select "dialog[aria-labelledby=surrender-heading][aria-describedby=surrender-warning]" do
          assert_select "button[type=button][autofocus]", text: "Seguir jugando"
          assert_select "button[type=button]", text: "Confirmar rendición"
        end
      end
    end
  end

  test "returning to play offers recovery of the same unstarted game" do
    post player_url, params: { player: { name: "Crucigramista" } }
    post games_url, params: { difficulty: "medio" }
    pending = response.parsed_body

    get root_url

    assert_response :success
    assert_select "[data-game-assignment-resume-url-value=?]", game_path(pending.fetch("id"))
    assert_select "[data-game-assignment-target=selection][hidden]"
    get game_url(pending.fetch("id"))
    assert_equal "pending", response.parsed_body.fetch("status")
    assert_nil response.parsed_body.fetch("started_at")
  end

  test "returning to play offers recovery only for the current player's running game" do
    post player_url, params: { player: { name: "Crucigramista" } }
    post games_url, params: { difficulty: "medio" }
    id = response.parsed_body.fetch("id")
    post start_game_url(id)
    started_at = response.parsed_body.fetch("started_at")
    post attempt_game_url(id), params: { answer: "frazada" }

    get root_url

    assert_response :success
    assert_select "[data-game-assignment-resume-url-value=?]", game_path(id)
    assert_select "[data-game-assignment-target=selection][hidden]"
    get game_url(id)
    assert_equal "in_progress", response.parsed_body.fetch("status")
    assert_equal 1, response.parsed_body.fetch("attempts_count")
    assert_equal started_at, response.parsed_body.fetch("started_at")

    open_session do |other_browser|
      other_browser.post player_url, params: { player: { name: "Otro jugador" } }
      other_browser.get root_url
      other_browser.assert_response :success
      other_browser.assert_select "[data-game-assignment-resume-url-value]", count: 0
      other_browser.get game_url(id)
      other_browser.assert_response :not_found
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
