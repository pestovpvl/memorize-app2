class Card < ApplicationRecord
  belongs_to :user
  belongs_to :leitner_card_box
  has_many :card_views, dependent: :destroy
  has_many :users, through: :card_views
  has_one_attached :word_audio

  before_save :reset_ai_cache_if_source_changed
  after_commit :enqueue_ai_cache_generation, on: %i[create update]

  def word=(value)
    value = value.strip unless value.nil?
    super(value)
  end

  validates :word, presence: true, uniqueness: { scope: :user_id, case_sensitive: false }
  validates :definition, presence: true

  def increment_show_count
    self.show_count += 1
    save
  end
  
  def remember
    next_box = leitner_card_box.next_box
    puts "Next box in remember: #{next_box.inspect}"

    if next_box
      # Move to the next box
      update(
        leitner_card_box: next_box,
        last_reviewed_at: Time.current
      )
    else
      unless update(
        learned: true
      )
        puts errors.full_messages
      end

    end
  end

  def forget
    # Move back to the first box
    update(
      leitner_card_box: LeitnerCardBox.first_box(user),
      last_reviewed_at: Time.current
    )
  end

  def ai_cache_missing?
    phonetic_transcription.blank? || example_sentence.blank? || !word_audio.attached?
  end

  private

  def reset_ai_cache_if_source_changed
    return unless will_save_change_to_word?

    self.phonetic_transcription = nil
    self.example_sentence = nil
    word_audio.purge if persisted? && word_audio.attached?
  end

  def enqueue_ai_cache_generation
    return unless should_generate_ai_cache?

    GenerateCardAiCacheJob.perform_later(id)
  end

  def should_generate_ai_cache?
    previous_changes.key?("id") ||
      previous_changes.key?("word") ||
      (previous_changes.key?("definition") && ai_cache_missing?)
  end
end
