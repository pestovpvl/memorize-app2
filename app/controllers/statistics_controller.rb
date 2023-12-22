class StatisticsController < ApplicationController
  def index
    service = CardStatisticsService.new(current_user)
    @daily_statistics = service.statistics_for_range(8.week.ago, Time.zone.now)
  end
end
