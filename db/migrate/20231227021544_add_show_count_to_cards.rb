class AddShowCountToCards < ActiveRecord::Migration[7.0]
  def change
    add_column :cards, :show_count, :integer
  end
end
