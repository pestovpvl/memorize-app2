class MobileExportService
  FORMAT = "memorize-rails-export".freeze
  VERSION = 1

  def initialize(user, created_at: Time.current)
    @user = user
    @created_at = created_at
  end

  def call
    boxes = @user.leitner_card_boxes.order(:repeat_period, :id)
    cards = @user.cards.order(:id)
    card_ids = cards.ids

    {
      format: FORMAT,
      version: VERSION,
      created_at: @created_at.iso8601(3),
      locale: @user.locale.presence || I18n.default_locale.to_s,
      settings: settings_payload,
      leitner_boxes: boxes.map { |box| box_payload(box) },
      cards: cards.map { |card| card_payload(card) },
      reviews: @user.card_views.where(card_id: card_ids).order(:id).map { |view| review_payload(view) }
    }
  end

  private

  def settings_payload
    setting = @user.setting
    {
      daily_goal: setting&.words_per_day_goal || 20,
      auto_play_pronunciation: setting&.auto_play_word_sound == true,
      time_zone: setting&.time_zone
    }
  end

  def box_payload(box)
    {
      id: box.id,
      repeat_period_days: box.repeat_period,
      created_at: box.created_at.iso8601(3),
      updated_at: box.updated_at.iso8601(3)
    }
  end

  def card_payload(card)
    {
      id: card.id,
      prompt: card.word,
      answer: card.definition,
      box_id: card.leitner_card_box_id,
      learned: card.learned == true,
      last_reviewed_at: card.last_reviewed_at&.iso8601(3),
      show_count: card.show_count || 0,
      phonetic_transcription: card.phonetic_transcription,
      example_sentence: card.example_sentence,
      created_at: card.created_at.iso8601(3),
      updated_at: card.updated_at.iso8601(3)
    }
  end

  def review_payload(view)
    {
      id: view.id,
      card_id: view.card_id,
      success: view.success == true,
      reviewed_at: (view.viewed_at || view.created_at).iso8601(3),
      created_at: view.created_at.iso8601(3)
    }
  end
end
