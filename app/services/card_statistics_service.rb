class CardStatisticsService
  def initialize(user)
    @user = user
  end

  def todays_statistics
    today_beginning = Time.now.beginning_of_day
    today_reviews = @user.card_reviews.where('card_reviews.created_at >= ?', today_beginning)

    today_right_answers = today_reviews.where(success: true).count
    today_wrong_answers = today_reviews.where(success: false).count
    today_total_reviews = today_right_answers + today_wrong_answers
    unless @user.setting
      Setting.create(user: @user)
    end

    {
      today_right: today_right_answers,
      today_wrong: today_wrong_answers,
      today_total: today_total_reviews,
      today_daily_goal: @user.setting.words_per_day_goal
    }
  end
end
