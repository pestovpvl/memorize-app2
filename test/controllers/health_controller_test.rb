require 'minitest/mock'
require 'test_helper'

class HealthControllerTest < ActionDispatch::IntegrationTest
  test "responds ok without authentication" do
    get "/up"
    assert_response :success
    assert_equal "ok", @response.body
  end

  test "returns service unavailable when database is down" do
    ActiveRecord::Base.connection_pool.stub(:with_connection, proc { raise StandardError, "db down" }) do
      get "/up"
    end

    assert_response :service_unavailable
    assert_equal "database unavailable", @response.body
  end
end
