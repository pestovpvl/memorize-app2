class AddWordsPerDayGoalToSettings < ActiveRecord::Migration[7.2]
  def change
    add_column :settings, :words_per_day_goal, :integer
  end
end
