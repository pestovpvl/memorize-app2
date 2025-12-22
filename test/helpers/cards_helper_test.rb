require 'test_helper'

class CardsHelperTest < ActionView::TestCase
  test 'daily_progress_percent returns 0 for zero or negative goals' do
    assert_equal 0, daily_progress_percent(5, 0)
    assert_equal 0, daily_progress_percent(5, -3)
  end

  test 'daily_progress_percent clamps to 100' do
    assert_equal 100, daily_progress_percent(10, 5)
  end

  test 'daily_progress_percent returns percentage with rounding' do
    assert_equal 50, daily_progress_percent(5, 10)
    assert_equal 33.33, daily_progress_percent(1, 3)
  end

  test 'daily_progress_percent returns 0 when no reviews' do
    assert_equal 0, daily_progress_percent(0, 10)
  end
end
