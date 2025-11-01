require 'test_helper'

class PagesControllerTest < ActionDispatch::IntegrationTest
  test "should get about page without authentication" do
    get about_path
    assert_response :success
    assert_select 'h1', text: /About MemorizeApp/i
  end

  test "should get features page without authentication" do
    get features_path
    assert_response :success
    assert_select 'h1', text: /Powerful Features/i
  end

  test "should get how_it_works page without authentication" do
    get how_it_works_path
    assert_response :success
    assert_select 'h1', text: /How MemorizeApp Works/i
  end

  test "should get benefits page without authentication" do
    get benefits_path
    assert_response :success
    assert_select 'h1', text: /Benefits/i
  end

  test "about page should contain SEO meta tags" do
    get about_path
    assert_response :success
    assert_select 'meta[name="description"]'
    assert_select 'meta[name="keywords"]'
  end

  test "features page should list key features" do
    get features_path
    assert_response :success
    assert_match /Leitner/i, response.body
    assert_match /AI-Powered/i, response.body
    assert_match /Spaced Repetition/i, response.body
  end

  test "how_it_works page should explain the Leitner system" do
    get how_it_works_path
    assert_response :success
    assert_match /Leitner System/i, response.body
    assert_match /Box/i, response.body
  end

  test "benefits page should highlight user value" do
    get benefits_path
    assert_response :success
    assert_match /Learn Faster/i, response.body
    assert_match /Remember Longer/i, response.body
  end
end
