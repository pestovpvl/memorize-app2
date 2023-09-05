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

  test 'should mark card as reminded if in last box and learned' do
    puts "Before: #{@card.leitner_card_box.inspect}"
    @card.leitner_card_box = @last_box
    @card.save!
    puts "After setting last box: #{@card.reload.leitner_card_box.inspect}"
    @card.remember
    puts "After remember: #{@card.reload.leitner_card_box.inspect}"
    assert @card.reload.leitner_card_box
    assert_equal true, @card.learned
  end  
end
