require "stringio"

class GenerateCardAiCacheJob < ApplicationJob
  queue_as :default

  RATE_LIMIT_ERROR = "Too many requests".freeze

  def perform(card_id)
    card = Card.find_by(id: card_id)
    return unless card

    word = card.word.to_s.strip
    return if word.blank?

    updates = {}
    transcription = OpenAiService.phonetic_transcription(word)
    sentence = OpenAiService.generate_sentence(word)

    updates[:phonetic_transcription] = transcription if cacheable_text?(transcription)
    updates[:example_sentence] = sentence if cacheable_text?(sentence)
    card.update!(updates) if updates.any?

    return if card.word_audio.attached?

    audio_binary = OpenAiService.speech_binary(word)
    return unless audio_binary.present?

    audio_service_env = ENV["AUDIO_ACTIVE_STORAGE_SERVICE"]
    service_name = audio_service_env.present? ? audio_service_env.to_sym : Rails.configuration.active_storage.service

    blob = ActiveStorage::Blob.create_and_upload!(
      io: StringIO.new(audio_binary),
      filename: "card-#{card.id}-word-audio.mp3",
      content_type: "audio/mpeg",
      service_name: service_name
    )

    card.word_audio.attach(blob)
  end

  private

  def cacheable_text?(value)
    value.present? && !value.start_with?(RATE_LIMIT_ERROR)
  end
end
