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

    blob = ActiveStorage::Blob.create_and_upload!(
      io: StringIO.new(audio_binary),
      filename: "card-#{card.id}-word-audio.mp3",
      content_type: "audio/mpeg",
      service_name: :beget_s3_audio
    )

    card.word_audio.attach(blob)
  end

  private

  def cacheable_text?(value)
    value.present? && !value.start_with?(RATE_LIMIT_ERROR)
  end
end
