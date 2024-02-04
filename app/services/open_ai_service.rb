class OpenAiService
  require 'faraday'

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
  end

  def translate
    response = connection.post do |req|
      req.body = request_body('Перевести на русский язык это слово"' + @word + '". Твой ответ должен содержать только перевод')
    end

    process_response(response)
  end

  def generate_sentence
    response = connection.post do |req|
      req.body = request_body("Generate meaningful sentences where the word '#{@word}' used. Please do not include any additional information or commentary. Just the sentence.")
    end

    process_response(response)
  end

  def phonetic_transcription
    response = connection.post do |req|
      req.body = request_body("Return me only phonetic transcription for the word '#{@word}' no any message from you or any additional words just phonetic transcription.")
    end

    process_response(response)
  end

  def card_explanation
    response = connection.post do |req|
      req.body = request_body('Перевести на русский с объяснением и добавь предложения на английком языке что бы показать как это используется в английском: ' + @word)
    end

    process_response(response)
  end

  private

  def connection
    Faraday.new(url: 'https://api.openai.com/v1/chat/completions') do |faraday|
      faraday.headers['Authorization'] = "Bearer #{ENV['OPENAI_API_KEY']}"
      faraday.headers['Content-Type'] = 'application/json'
      faraday.adapter Faraday.default_adapter
    end
  end

  def request_body(content)
    {
      "max_tokens": 500,
      "model": 'gpt-3.5-turbo',
      "temperature": 0.9,
      "top_p": 1,
      "frequency_penalty": 0,
      "presence_penalty": 0,
      "messages": [
        {
          role: 'user',
          content: content
        }
      ],
      "stop": ["\n", ' Human:', ' AI:']
    }.to_json
  end

  def process_response(response)
    if response.status == 200
      data = JSON.parse(response.body)
      data['choices'][0]['message']['content']
    else
      puts "Request failed with status code #{response.status}"
      [] # Set default value or handle the error case appropriately
    end
  end
end
