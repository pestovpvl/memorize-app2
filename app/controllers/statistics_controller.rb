class StatisticsController < ApplicationController
  def index
    service = CardStatisticsService.new(current_user)
    if !current_user.cards.empty?
      @count_total_words = current_user.cards.count
      @count_learned_words = current_user.cards.where(learned: true).count
      @days_difference = ((Time.now - User.first.cards.first.created_at) / 1.day).floor
      @days_for_statistics = 60
      @daily_statistics = ->(start_date, end_date) { service.statistics_for_range_daily(start_date, end_date) }
      @statistics_for_range = ->(start_date, end_date) { service.statistics_for_range(start_date, end_date) }
    else
      redirect_to cards_url, notice: 'Статистика пуста'
    end
  end
end
