require 'test_helper'

class PagesControllerTest < ActionDispatch::IntegrationTest
  test "should get about page without authentication" do
    get about_path
    assert_response :success
    assert_select 'h1', text: /About MemorizeApp|О MemorizeApp/i
  end

  test "should get features page without authentication" do
    get features_path
    assert_response :success
    assert_select 'h1', text: /Powerful Features|Мощные функции/i
  end

  test "should get how_it_works page without authentication" do
    get how_it_works_path
    assert_response :success
    assert_select 'h1', text: /How MemorizeApp Works|Как работает MemorizeApp/i
  end

  test "should get benefits page without authentication" do
    get benefits_path
    assert_response :success
    assert_select 'h1', text: /Benefits|Преимущества/i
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
    assert_match /Leitner|Лейтнер/i, response.body
    assert_match /AI-Powered|ИИ|искусственный интеллект/i, response.body
  end

  test "how_it_works page should explain the Leitner system" do
    get how_it_works_path
    assert_response :success
    assert_match /Leitner System|Система Лейтнера/i, response.body
    assert_match /Box|Коробк/i, response.body
  end

  test "benefits page should highlight user value" do
    get benefits_path
    assert_response :success
    assert_match /Learn Faster|Учитесь быстрее/i, response.body
    assert_match /Remember Longer|Запоминайте дольше/i, response.body
  end

  test "should display English content when locale is en" do
    get about_path(locale: :en)
    assert_response :success
    assert_match /About MemorizeApp/i, response.body
    assert_match /Science-Based Learning/i, response.body
  end

  test "should display Russian content when locale is ru" do
    get about_path(locale: :ru)
    assert_response :success
    assert_match /О MemorizeApp/i, response.body
    assert_match /Научно обоснованное обучение/i, response.body
  end

  test "should detect browser language from Accept-Language header" do
    get about_path, headers: { 'HTTP_ACCEPT_LANGUAGE' => 'ru-RU,ru;q=0.9,en;q=0.8' }
    assert_response :success
    assert_match /О MemorizeApp/i, response.body
  end
end
