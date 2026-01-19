require "test_helper"

class RootRoutingTest < ActionDispatch::IntegrationTest
  test "unauthenticated root shows about page" do
    get "/"

    assert_response :success
    assert_includes response.body, "About MemorizeApp"
  end

  test "authenticated root shows learn page" do
    sign_in users(:one)

    get "/"

    assert_response :success
    assert_includes response.body, "Generate Sentence"
  end

  test "root helpers resolve" do
    assert_equal "/", Rails.application.routes.url_helpers.authenticated_root_path
    assert_equal "/", Rails.application.routes.url_helpers.unauthenticated_root_path
  end
end
