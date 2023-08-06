class CreateCardReviews < ActiveRecord::Migration[7.0]
  def change
    create_table :card_reviews do |t|
      t.references :card, null: false, foreign_key: true
      t.boolean :success, null: false
      t.timestamps
    end
  end
end
