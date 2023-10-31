class AddLearnedToCards < ActiveRecord::Migration[7.0]
  def change
    add_column :cards, :learned, :boolean, default: false
  end
end
