class StatisticsController < ApplicationController
  def index
    service = CardStatisticsService.new(current_user)
    current_user_cards = current_user.cards
    if !current_user_cards.empty?
      @count_total_words = current_user_cards.count
      @count_learned_words = current_user_cards.where(learned: true).count
      @learned_days = ((Time.now - current_user.cards.first.created_at) / 1.day).floor
      @days_for_statistics = 30

      start_date = @days_for_statistics.days.ago.to_date
      end_date = Date.today
      @daily_statistics = ->(start_date, end_date) { service.statistics_for_range_daily(start_date, end_date) }
      @statistics_for_range = ->(start_date, end_date) { service.statistics_for_range(start_date, end_date) }
      
      @viewed_cards_today = current_user.cards_viewed_today
    else
      redirect_to cards_url, notice: 'Статистика пуста'
    end
  end
end
