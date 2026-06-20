# in test/models/card_test.rb

require 'test_helper'
require 'stringio'

class CardTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper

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

  test 'enqueues ai cache generation on create' do
    assert_enqueued_with(job: GenerateCardAiCacheJob) do
      Card.create!(
        word: 'fresh_word',
        definition: 'fresh_definition',
        user: @user,
        leitner_card_box: @box1
      )
    end
  end

  test 'resets ai cache and enqueues regeneration when word changes' do
    card = Card.create!(
      word: 'word_to_change',
      definition: 'definition',
      user: @user,
      leitner_card_box: @box1
    )
    clear_enqueued_jobs

    card.update_columns(
      phonetic_transcription: '/old/',
      example_sentence: 'Old sentence'
    )
    card.word_audio.attach(
      io: StringIO.new('audio'),
      filename: 'audio.mp3',
      content_type: 'audio/mpeg'
    )

    assert_enqueued_with(job: GenerateCardAiCacheJob) do
      card.update!(word: 'updated_word')
    end

    card.reload
    assert_nil card.phonetic_transcription
    assert_nil card.example_sentence
    assert_not card.word_audio.attached?
  end

  test 'enqueues ai cache generation when definition is edited and cache is missing' do
    card = Card.create!(
      word: 'stable_word',
      definition: 'old_definition',
      user: @user,
      leitner_card_box: @box1
    )
    clear_enqueued_jobs

    assert_enqueued_with(job: GenerateCardAiCacheJob) do
      card.update!(definition: 'new_definition')
    end
  end
end
