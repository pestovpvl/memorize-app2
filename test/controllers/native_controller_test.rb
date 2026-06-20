require "test_helper"

class NativeControllerTest < ActionDispatch::IntegrationTest
  test "serves android path configuration without authentication" do
    get "/native/path_configuration/android_v1.json"

    assert_response :success
    assert_equal "application/json", response.media_type

    payload = JSON.parse(response.body)
    assert_equal({}, payload["settings"])
    assert payload["rules"].is_a?(Array)
    assert_operator payload["rules"].length, :>=, 2
    assert_equal [".*"], payload["rules"][0]["patterns"]
    assert_equal "hotwire://fragment/web/no_toolbar", payload["rules"][0]["properties"]["uri"]
  end
end
