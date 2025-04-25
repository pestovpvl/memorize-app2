class CreateCardViews < ActiveRecord::Migration[8.0]
  def change
    create_table :card_views do |t|
      t.references :user, null: false, foreign_key: true
      t.references :card, null: false, foreign_key: true
      t.datetime :viewed_at

      t.timestamps
    end
  end
end
