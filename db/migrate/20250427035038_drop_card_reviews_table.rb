class DropCardReviewsTable < ActiveRecord::Migration[8.0]
  def change
    drop_table :card_reviews
  end  
end
