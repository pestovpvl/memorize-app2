class RenameCardViewsToCardStatistics < ActiveRecord::Migration[8.0]
  def change
    # Remove old foreign keys
    remove_foreign_key :card_views, :cards
    remove_foreign_key :card_views, :users

    # Rename the table
    rename_table :card_views, :card_statistics

    # Add foreign keys back to the new table
    add_foreign_key :card_statistics, :cards
    add_foreign_key :card_statistics, :users
  end
end
