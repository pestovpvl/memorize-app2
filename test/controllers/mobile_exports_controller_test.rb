require "test_helper"

class MobileExportsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
  end

  test "requires authentication" do
    get mobile_export_url
    assert_redirected_to new_user_session_url
  end

  test "exports only the current user data with stable format" do
    sign_in @user

    get mobile_export_url

    assert_response :success
    assert_equal "application/json", response.media_type
    assert_match(/attachment/, response.headers["content-disposition"])

    payload = JSON.parse(response.body)
    assert_equal "memorize-rails-export", payload["format"]
    assert_equal 1, payload["version"]
    assert_equal @user.locale, payload["locale"]
    assert_equal @user.cards.order(:id).pluck(:id), payload["cards"].pluck("id")
    assert_equal @user.leitner_card_boxes.order(:repeat_period, :id).pluck(:id),
                 payload["leitner_boxes"].pluck("id")
    assert_equal @user.card_views.order(:id).pluck(:id), payload["reviews"].pluck("id")
    assert_not_includes payload["cards"].pluck("id"), cards(:two).id
  end
end
