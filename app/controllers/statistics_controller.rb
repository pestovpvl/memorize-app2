class StatisticsController < ApplicationController
  def index
    service = CardStatisticsService.new(current_user)
    @days_for_statistics = 60
    @daily_statistics = ->(start_date, end_date) { service.statistics_for_range_daily(start_date, end_date) }
    @statistics_for_range = ->(start_date, end_date) { service.statistics_for_range(start_date, end_date) }
  end
end
