class CardStatisticsService
  def initialize(user)
    @user = user
  end

  def todays_statistics
    statistics_for_date(Time.zone.now)
  end

  def statistics_for_date(date)
    beginning_of_day = date.beginning_of_day
    end_of_day = date.end_of_day
    daily_reviews = @user.card_reviews.where(created_at: beginning_of_day..end_of_day)

    right_answers = daily_reviews.where(success: true).count
    wrong_answers = daily_reviews.where(success: false).count
    total_reviews = right_answers + wrong_answers

    {
      right_answers: right_answers,
      wrong_answers: wrong_answers,
      total_reviews: total_reviews,
      daily_goal: @user.setting&.words_per_day_goal || 0
    }
  end

  def statistics_for_range(start_date, end_date)
    (start_date.to_date..end_date.to_date).map do |date|
      [date, statistics_for_date(date)]
    end.to_h
  end
end
