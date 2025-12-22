class CardStatisticsService
  def initialize(user)
    @user = user
  end

  def todays_statistics(time_zone, daily_goal: 0)
    statistics_for_range(
      Time.now.in_time_zone(time_zone).beginning_of_day,
      Time.now.in_time_zone(time_zone),
      daily_goal: daily_goal
    )
  end

  def statistics_for_range(start_date, end_date, daily_goal: 0)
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
      daily_goal: daily_goal.to_i
    }
  end

  def statistics_for_range_daily(start_date, end_date, daily_goal: 0)
    card_views = @user.card_views.where(created_at: start_date.beginning_of_day..end_date.end_of_day)
  
    (start_date.to_date..end_date.to_date).map do |date|
      day_start = date.beginning_of_day
      day_end = date.end_of_day
      daily_views = card_views.select { |view| view.created_at.between?(day_start, day_end) }
  
      right_answers = daily_views.count { |view| view.success }
      wrong_answers = daily_views.count { |view| !view.success }
      total_reviews = right_answers + wrong_answers
  
      [date, {
        right_answers: right_answers,
        wrong_answers: wrong_answers,
        total_reviews: total_reviews,
        daily_goal: daily_goal.to_i
      }]
    end.to_h
  end  
end
