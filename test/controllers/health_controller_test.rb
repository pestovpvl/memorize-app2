require 'test_helper'

class HealthControllerTest < ActionDispatch::IntegrationTest
  test "responds ok without authentication" do
    get "/up"
    assert_response :success
    assert_equal "ok", @response.body
  end
end
