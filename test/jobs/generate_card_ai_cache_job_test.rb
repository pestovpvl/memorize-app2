require "test_helper"
require "mocha/minitest"
require "stringio"

class GenerateCardAiCacheJobTest < ActiveJob::TestCase
  setup do
    @user = User.create!(email: "generate-cache@example.com", password: "1234qwer")
    @box = @user.leitner_card_boxes.find_by!(repeat_period: 1)
    @card = Card.create!(word: "focus", definition: "definition", user: @user, leitner_card_box: @box)
    clear_enqueued_jobs
  end

  test "caches transcription sentence and audio" do
    OpenAiService.stubs(:phonetic_transcription).returns("/focus/")
    OpenAiService.stubs(:generate_sentence).returns("Stay focused every day.")
    OpenAiService.stubs(:speech_binary).returns("fake-mp3-binary")

    GenerateCardAiCacheJob.perform_now(@card.id)
    @card.reload

    assert_equal "/focus/", @card.phonetic_transcription
    assert_equal "Stay focused every day.", @card.example_sentence
    assert @card.word_audio.attached?
  end

  test "skips non cacheable text and blank audio response" do
    OpenAiService.stubs(:phonetic_transcription).returns("Too many requests. Please wait a bit and try again.")
    OpenAiService.stubs(:generate_sentence).returns("")
    OpenAiService.stubs(:speech_binary).returns(nil)

    GenerateCardAiCacheJob.perform_now(@card.id)
    @card.reload

    assert_nil @card.phonetic_transcription
    assert_nil @card.example_sentence
    assert_not @card.word_audio.attached?
  end

  test "does not request audio when attachment already exists" do
    @card.word_audio.attach(io: StringIO.new("existing-audio"), filename: "existing.mp3", content_type: "audio/mpeg")

    OpenAiService.stubs(:phonetic_transcription).returns("/focus/")
    OpenAiService.stubs(:generate_sentence).returns("Stay focused every day.")
    OpenAiService.expects(:speech_binary).never

    GenerateCardAiCacheJob.perform_now(@card.id)
    @card.reload

    assert @card.word_audio.attached?
    assert_equal "/focus/", @card.phonetic_transcription
    assert_equal "Stay focused every day.", @card.example_sentence
  end

  test "uses AUDIO_ACTIVE_STORAGE_SERVICE override when set" do
    OpenAiService.stubs(:phonetic_transcription).returns("/focus/")
    OpenAiService.stubs(:generate_sentence).returns("Stay focused every day.")
    OpenAiService.stubs(:speech_binary).returns("fake-mp3-binary")

    ENV["AUDIO_ACTIVE_STORAGE_SERVICE"] = "local"
    ENV["S3_AUDIO_PREFIX"] = "audio"

    GenerateCardAiCacheJob.perform_now(@card.id)
    @card.reload

    assert @card.word_audio.attached?
    assert_equal "local", @card.word_audio.blob.service_name
    assert_match %r{\Aaudio/}, @card.word_audio.blob.key
  ensure
    @card&.word_audio&.purge
    ENV.delete("S3_AUDIO_PREFIX")
    ENV.delete("AUDIO_ACTIVE_STORAGE_SERVICE")
  end

  test "auto-selects beget_s3_audio when default service is beget_s3 and audio config exists" do
    OpenAiService.stubs(:phonetic_transcription).returns("/focus/")
    OpenAiService.stubs(:generate_sentence).returns("Stay focused every day.")
    OpenAiService.stubs(:speech_binary).returns("fake-mp3-binary")

    ENV.delete("AUDIO_ACTIVE_STORAGE_SERVICE")

    blob = ActiveStorage::Blob.create_and_upload!(
      io: StringIO.new("fake"),
      filename: "temp.mp3",
      content_type: "audio/mpeg"
    )

    Rails.configuration.active_storage.stubs(:service).returns(:beget_s3)
    Rails.application.config.active_storage.stubs(:service_configurations).returns({ "beget_s3_audio" => {} })
    ActiveStorage::Blob.expects(:create_and_upload!).with(has_entry(:service_name, :beget_s3_audio)).returns(blob)

    GenerateCardAiCacheJob.perform_now(@card.id)
  end
end
