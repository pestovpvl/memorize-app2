class AddAutoPlayWordSoundToUsers < ActiveRecord::Migration[7.0]
  def change
    add_column :settings, :auto_play_word_sound, :boolean
  end
end
