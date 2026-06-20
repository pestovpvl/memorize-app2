require "test_helper"
require "stringio"

class BackfillCardAiCacheJobTest < ActiveJob::TestCase
  setup do
    @user = User.create!(email: "backfill-user@example.com", password: "1234qwer")
    @other_user = User.create!(email: "backfill-other@example.com", password: "1234qwer")
    @box = @user.leitner_card_boxes.find_by!(repeat_period: 1)
    @other_box = @other_user.leitner_card_boxes.find_by!(repeat_period: 1)
  end

  test "enqueues generation only for cards with missing cache" do
    complete_card = Card.create!(
      word: "complete",
      definition: "definition",
      user: @user,
      leitner_card_box: @box
    )
    complete_card.update_columns(
      phonetic_transcription: "/kəmˈpliːt/",
      example_sentence: "This cache is ready."
    )
    complete_card.word_audio.attach(
      io: StringIO.new("audio"),
      filename: "ready.mp3",
      content_type: "audio/mpeg"
    )
    complete_card.reload

    missing_cache = Card.create!(
      word: "missing",
      definition: "definition",
      user: @user,
      leitner_card_box: @box
    )
    clear_enqueued_jobs

    refute BackfillCardAiCacheJob.new.send(:missing_ai_cache?, complete_card)
    assert BackfillCardAiCacheJob.new.send(:missing_ai_cache?, missing_cache)

    assert_enqueued_jobs 1, only: GenerateCardAiCacheJob do
      BackfillCardAiCacheJob.perform_now(user_id: @user.id)
    end

    job = enqueued_jobs.find { |entry| entry[:job] == GenerateCardAiCacheJob }
    assert_equal [missing_cache.id], job[:args]
  end

  test "supports user scoped backfill" do
    user_card = Card.create!(
      word: "user-word",
      definition: "definition",
      user: @user,
      leitner_card_box: @box
    )
    Card.create!(
      word: "other-word",
      definition: "definition",
      user: @other_user,
      leitner_card_box: @other_box
    )
    clear_enqueued_jobs

    assert_enqueued_jobs 1, only: GenerateCardAiCacheJob do
      BackfillCardAiCacheJob.perform_now(user_id: @user.id)
    end

    job = enqueued_jobs.find { |entry| entry[:job] == GenerateCardAiCacheJob }
    assert_equal [user_card.id], job[:args]
  end

  test "respects limit option" do
    3.times do |index|
      Card.create!(
        word: "word-#{index}",
        definition: "definition",
        user: @user,
        leitner_card_box: @box
      )
    end
    clear_enqueued_jobs

    assert_enqueued_jobs 2, only: GenerateCardAiCacheJob do
      BackfillCardAiCacheJob.perform_now(user_id: @user.id, limit: 2, batch_size: 2)
    end
  end
end
