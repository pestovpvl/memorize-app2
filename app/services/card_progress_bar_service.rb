class CardProgressBarService
  def initialize(card, user)
    @user = user
    @card = card
  end

  def progress
    count_user_card_boxes = @user.leitner_card_boxes.count
    return 0 if count_user_card_boxes.zero? || @card.nil?

    current_box = @card.leitner_card_box
    # calculate the progress
    (current_box.repeat_period.to_f / count_user_card_boxes.to_f * 100).round
  end
end
