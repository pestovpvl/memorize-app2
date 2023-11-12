class AddDailyGoalToSettings < ActiveRecord::Migration[7.0]
  def change
    add_column :settings, :daily_goal, :integer
  end
end
