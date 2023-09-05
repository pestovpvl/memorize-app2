# in test/models/card_test.rb

require 'test_helper'

class CardTest < ActiveSupport::TestCase
  def setup
    @user = users(:one)

    @box1 = leitner_card_boxes(:box1)
    @box2 = leitner_card_boxes(:box2)
    @last_box = leitner_card_boxes(:box3)
    
    @card = cards(:one)
  end

  test 'should remember card' do
    @card.remember

    assert_equal @box2, @card.reload.leitner_card_box
  end

  test 'should forget card' do
    @card.leitner_card_box = @box2
    @card.save
    @card.forget

    assert_equal @box1, @card.reload.leitner_card_box
  end

  test 'should remove card in last box' do
    @card.leitner_card_box = @last_box
    @card.save
    @card.remember

    assert_raises(ActiveRecord::RecordNotFound) { @card.reload }
  end

  # New test to check if card in last box is marked as reminded
  test 'should mark card as reminded if in last box and learned' do
    @card.leitner_card_box = @last_box
    @card.save
    
    @card.mark_as_learned # or however you update the learned status

    assert_nil @card.reload.leitner_card_box
    assert @card.reminded
  end
end
