module CardsHelper
  def daily_progress_percent(total_reviews, daily_goal)
    goal = daily_goal.to_i
    return 0 if goal <= 0

    percent = (total_reviews.to_f / goal) * 100
    percent = 100 if percent > 100
    percent = 0 if percent.negative?
    percent.round(2)
  end
end
