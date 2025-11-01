class UpdateWordCardJob < ApplicationJob
  queue_as :default

  def perform(card, user = User.where(email: "1@1.com"))
    return unless card
    
    translation = OpenAiService.translate(card.word)
    sleep 3
    card.update(definition: translation)
  end
end
