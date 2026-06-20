require "openai"
require "base64"

class OpenAiService
  def initialize(word)
    @word = word
    @client = OpenAI::Client.new(access_token: ENV["OPENAI_API_KEY"])
  end

  # ==== CLASS METHODS ====
  def self.translate(word)
    new(word).translate
  end

  def self.generate_sentence(message)
    new(message).generate_sentence
  end

  def self.phonetic_transcription(word)
    new(word).phonetic_transcription
  end

  def self.card_explanation(word)
    new(word).card_explanation
  end

  def self.speech_text(text)
    new(text).speech_text
  end

  def self.speech_binary(text)
    new(text).speech_binary
  end

  # ==== INSTANCE METHODS (Rails way public) ====
  def translate
    prompt = "Переведи на русский язык это слово \"#{@word}\". Ответ должен содержать только перевод."
    call_openai(prompt)
  end

  def generate_sentence
    prompt = "Generate a meaningful sentence where the word '#{@word}' is used. No commentary, only the sentence."
    call_openai(prompt)
  end

  def phonetic_transcription
    prompt = "Return only the phonetic transcription for the word '#{@word}', no extra words."
    call_openai(prompt)
  end

  def card_explanation
    prompt = "Переведи на русский и добавь объяснение этого слова и как оно может использоваться. Примеры не нужны: #{@word}"
    call_openai(prompt)
  end

  def speech_text
    audio_binary = speech_binary
    return "Too many requests. Please wait a bit and try again." if audio_binary.blank?

    Base64.strict_encode64(audio_binary)
  end

  def speech_binary
    response = @client.audio.speech(
      parameters: {
        model: "tts-1",
        input: @word,
        voice: "alloy",
        response_format: "mp3",
        speed: 1.0
      }
    )

    response
  rescue Faraday::TooManyRequestsError
    nil
  end

  # ==== HELPER ====
  def call_openai(prompt)
    response = @client.chat(
      parameters: {
        model: "gpt-4o",
        messages: [{ role: "user", content: prompt }],
        temperature: 0.9,
        max_tokens: 500
      }
    )
    response.dig("choices", 0, "message", "content")
  rescue Faraday::TooManyRequestsError
    "Too many requests. Please wait a bit and try again."
  end
end