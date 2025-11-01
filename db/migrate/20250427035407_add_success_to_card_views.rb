class AddSuccessToCardViews < ActiveRecord::Migration[8.0]
  def change
    add_column :card_views, :success, :boolean, null: false, default: false 
  end
end
