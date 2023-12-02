class AddTimeZoneToSettings < ActiveRecord::Migration[7.0]
  def change
    add_column :settings, :time_zone, :string
  end
end
