require "test_helper"

class Admin::UsersControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:one)
    @admin.update!(role: "admin", active: true)
    sign_in_as(@admin)
  end

  test "should get index" do
    get admin_users_url
    assert_response :success
  end

  test "should get new" do
    get new_admin_user_url
    assert_response :success
  end

  test "should get edit" do
    user = users(:two)
    get edit_admin_user_url(user)
    assert_response :success
  end
end
