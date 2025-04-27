class CardStatisticsService
  def initialize(user)
    @user = user
  end

  def todays_statistics(time_zone)
    statistics_for_range(Time.now.beginning_of_day, Time.now.in_time_zone(time_zone))
  end

  def statistics_for_range(start_date, end_date)
    start_date = start_date.beginning_of_day
    end_date = end_date.end_of_day
    total_reviews_within_range = @user.card_views.where(created_at: start_date..end_date)
    right_answers = total_reviews_within_range.where(success: true).count
    wrong_answers = total_reviews_within_range.where(success: false).count
    total_reviews = right_answers + wrong_answers

    {
      right_answers: right_answers,
      wrong_answers: wrong_answers,
      total_reviews: total_reviews,
      daily_goal: 0
    }
  end

  def statistics_for_range_daily(start_date, end_date)
    (start_date.to_date..end_date.to_date).map do |date|
      [date, statistics_for_range(date, date)]
    end.to_h
  end
end
