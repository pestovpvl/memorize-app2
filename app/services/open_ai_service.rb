require 'openai'

class OpenAiService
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

  def initialize(word)
    @word = word
    @client = OpenAI::Client.new(access_token: ENV['OPENAI_API_KEY'])
  end

  def translate
    prompt = "Перевести на русский язык это слово \"#{@word}\". Твой ответ должен содержать только перевод"
    call_openai(prompt)
  end

  def generate_sentence
    prompt = "Generate meaningful sentences where the word '#{@word}' is used. Please do not include any additional information or commentary. Just the sentence."
    call_openai(prompt)
  end

  def phonetic_transcription
    prompt = "Return me only phonetic transcription for the word '#{@word}' without any message or extra words."
    call_openai(prompt)
  end

  def card_explanation
    prompt = "Переведи на русский с объяснением и добавь предложения на английском языке, чтобы показать, как это используется: #{@word}"
    call_openai(prompt)
  end

  private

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