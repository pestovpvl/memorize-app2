require 'test_helper'

class CardStatisticsServiceTest < ActiveSupport::TestCase
  test 'todays_statistics includes daily_goal' do
    user = users(:one)
    stats = CardStatisticsService.new(user).todays_statistics('UTC', daily_goal: 25)

    assert_equal 25, stats[:daily_goal]
  end

  test 'todays_statistics coerces nil daily_goal to zero' do
    user = users(:one)
    stats = CardStatisticsService.new(user).todays_statistics('UTC', daily_goal: nil)

    assert_equal 0, stats[:daily_goal]
  end
end
