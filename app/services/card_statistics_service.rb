class CardStatisticsService
  def initialize(user)
    @user = user
  end

  def todays_statistics
    today_beginning = Time.now.beginning_of_day
    today_reviews = @user.card_reviews.where('card_reviews.created_at >= ?', today_beginning)

    right_answers = today_reviews.where(success: true).count
    wrong_answers = today_reviews.where(success: false).count
    total_reviews = right_answers + wrong_answers
    unless @user.user_preference
      Setting.create(user: @user)
    end

    {
      right: right_answers,
      wrong: wrong_answers,
      total: total_reviews,
      daily_goal: @user.user_preference.daily_goal
    }
  end
end
