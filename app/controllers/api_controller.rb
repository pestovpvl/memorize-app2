# app/controllers/api_controller.rb

class ApiController < ApplicationController
  require 'faraday'

  def gpt_sentence
    return unless params[:message].present?
    @result = OpenAiService.generate_sentence(params[:message])
    render json: { result: @result }
  end

  def gpt_read_text
    return unless params[:text].present?

    audio_base64 = OpenAiService.speech_text(params[:text])
    render json: { audio: audio_base64 }
  end

  def gpt_phonetic_transcription
    return unless params[:word].present?

    @result = OpenAiService.phonetic_transcription(params[:word])
    render json: { result: @result }
  end

  def gpt_card_explanation
    return unless params[:word].present?

    @result = OpenAiService.card_explanation(params[:word])
    render json: { result: @result }
  end

  def gpt_card_translate
    return unless params[:word].present?
    @result = OpenAiService.translate(params[:word])

    if response.status == 200
      data = JSON.parse(response.body)
      @result = data['choices'][0]['message']['content']
    else
      puts "Request failed with status code #{response.status}"
      @result = [] # Set default value or handle the error case appropriately
    end
    
    render json: { result: @result }
  end
end
