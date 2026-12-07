require "test_helper"

class Admin::SettingsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:one)
    @admin.update!(role: "admin", active: true)
    sign_in_as(@admin)
  end

  test "should get edit" do
    get edit_admin_settings_url
    assert_response :success
  end

  test "should update settings" do
    patch admin_settings_url, params: {
      app_setting: {
        source_url: "https://example.com/catalog",
        welcome_text: "Bienvenido al juego"
      }
    }

    assert_redirected_to edit_admin_settings_url

    setting = AppSetting.find_by!(source_url: "https://example.com/catalog")
    assert_equal "https://example.com/catalog", setting.source_url
    assert_equal "Bienvenido al juego", setting.welcome_text
  end
end
