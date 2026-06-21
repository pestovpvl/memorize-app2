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

    if audio_service_env.present?
      service_name = audio_service_env.to_sym
    else
      configs = Rails.configuration.active_storage.service_configurations
      # Auto-select :beget_s3_audio only when the app is configured to use S3 by default
      if Rails.configuration.active_storage.service == :beget_s3 && configs&.key?("beget_s3_audio")
        service_name = :beget_s3_audio
      else
        service_name = Rails.configuration.active_storage.service
      end
    end

    blob = ActiveStorage::Blob.create_and_upload!(
      io: StringIO.new(audio_binary),
      filename: "card-#{card.id}-word-audio.mp3",
      content_type: "audio/mpeg",
      service_name: service_name,
      key: audio_storage_key
    )

    card.word_audio.attach(blob)
  end

  private

  def audio_storage_key
    prefix = ENV["S3_AUDIO_PREFIX"].to_s.strip.delete_prefix("/").delete_suffix("/")
    key = ActiveStorage::Blob.generate_unique_secure_token

    prefix.present? ? "#{prefix}/#{key}" : key
  end

  def cacheable_text?(value)
    value.present? && !value.start_with?(RATE_LIMIT_ERROR)
  end
end
