class AddAiContentToCards < ActiveRecord::Migration[8.0]
  def change
    add_column :cards, :phonetic_transcription, :string
    add_column :cards, :example_sentence, :text
  end
end
