require "test_helper"
require 'mocha/minitest'

class UpdateWordCardJobTest < ActiveJob::TestCase
  setup do
    @user = User.create!(email: "test2@1.com", password: '1234qwer')
    @leitner_box = leitner_card_boxes(:box1)
    @card = Card.create!(word: 'word', definition: 'definition', user: @user, leitner_card_box: @leitner_box)
    OpenAiService.any_instance.stubs(:translate).returns("translated word")
 end

  test 'job does not perform with nil card' do
    assert_no_difference 'Card.count' do
      UpdateWordCardJob.perform_now(nil)
    end
  end

  test 'job updates card definition with translation' do
    assert_changes '@card.reload.definition', from: 'definition', to: "translated word" do
      UpdateWordCardJob.perform_now(@card)
    end
  end

  test 'job handles user specification' do
    assert_nothing_raised do
      UpdateWordCardJob.perform_now(@card, @user)
    end
  end
end
