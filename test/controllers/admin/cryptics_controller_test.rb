require "test_helper"

class Admin::CrypticsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:one)
    @admin.update!(role: "admin", active: true)
    sign_in_as(@admin)
  end

  test "should get index" do
    get admin_cryptics_url
    assert_response :success
  end

  test "should activate cryptic" do
    cryptic = cryptics(:camisa)
    cryptic.update!(active: false)

    patch activate_admin_cryptic_url(cryptic)

    assert_redirected_to admin_cryptics_url
    assert cryptic.reload.active?
  end

  test "should deactivate cryptic" do
    cryptic = cryptics(:camisa)

    patch deactivate_admin_cryptic_url(cryptic)

    assert_redirected_to admin_cryptics_url
    assert_not cryptic.reload.active?
  end

  test "editor cannot access cryptics management" do
    editor = users(:two)
    editor.update!(role: "editor", active: true)
    sign_in_as(editor)

    get admin_cryptics_url

    assert_response :redirect
  end
end
