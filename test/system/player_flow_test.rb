require "application_system_test_case"

class PlayerFlowTest < ApplicationSystemTestCase
  test "a visitor can choose a name and view their streak" do
    visit root_path
    click_link "Elegir nombre"
    fill_in "player_name", with: "Crucigramista"
    click_button "Jugar con este nombre"

    assert_current_path root_path
    assert_text "Hola, Crucigramista. Ya podés jugar."

    click_link "Mi racha"

    assert_current_path streak_path
    assert_selector "h1", text: "Mi racha"
  end
end
