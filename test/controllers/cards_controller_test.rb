require 'test_helper'
require 'pry'

class CardsControllerTest < ActionDispatch::IntegrationTest
  # Include Devise test helpers
  include Devise::Test::IntegrationHelpers
  setup do
    @user = users(:one)
    @user2 = users(:two)
    @leitner_box = leitner_card_boxes(:box1)
    @leitner_box2 = leitner_card_boxes(:box2)
    @card = cards(:one)

    sign_in @user
  end

  test 'should get index' do
    sign_out @user
    sign_in @user2

    get cards_url
    assert_response :success

    assert_includes @response.body, 'data-controller="search_card"'
  end

  test 'should return cards as json for current user' do
    other_user_card = Card.create!(word: 'word', definition: 'definition', user: @user2, leitner_card_box: @leitner_box2)

    get cards_url(format: :json)

    assert_response :success
    body = JSON.parse(@response.body)
    first_card = body.find { |c| c["id"] == @card.id }

    assert_nil body.find { |c| c["id"] == other_user_card.id }
    assert_equal @card.word, first_card["word"]
    assert_equal @card.definition, first_card["definition"]
    assert_match %r{/cards/#{@card.id}}, first_card["url"]
  end

  test 'should get new' do
    get new_card_url
    assert_response :success
  end

  test 'should create card' do
    word = @card.word + 'aa'

    assert_difference('Card.count') do
      post cards_url,
           params: { card: { definition: @card.definition, leitner_card_box_id: @card.leitner_card_box_id,
                             word: word } }
    end

    new_card = @user.cards.find_by!(word: word)
    notice = flash[:notice].with_indifferent_access

    assert_redirected_to new_card_path
    assert_equal 'Карточка успешно создана', notice[:text]
    assert_equal card_path(new_card), notice[:link]
    assert_equal 'Посмотреть', notice[:link_text]

    follow_redirect!
    assert_response :success
    assert_includes @response.body, 'Карточка успешно создана'
    assert_includes @response.body, "href=\"#{card_path(new_card)}\""
    assert_includes @response.body, 'Посмотреть'
  end

  test 'should show card' do
    get card_url(@user.cards.first)
    assert_response :success
  end

  test 'show renders word voice controls without inline javascript' do
    card = Card.create!(
      word: "it's </svg><script>alert(1)</script>",
      definition: 'definition',
      user: @user,
      leitner_card_box: @leitner_box
    )

    get card_url(card)

    assert_response :success
    assert_not_includes @response.body, 'onclick='
    assert_not_includes @response.body, "speakText('"
    assert_not_includes @response.body, '<script>alert(1)</script>'
    assert_not_includes @response.body, '</svg><script>alert(1)</script>'
    assert_includes @response.body, 'data-action="click->word_voice#speak"'
    assert_includes @response.body, 'data-word_voice-word-value='
    assert_includes @response.body, '&lt;script&gt;alert(1)&lt;/script&gt;'
  end

  test 'should get edit' do
    get edit_card_url(@card)
    assert_response :success
  end

  test 'should destroy card' do
    assert_difference('Card.count', -1) do
      delete card_url(@card)
    end

    assert_redirected_to cards_url
  end

  test 'should not show card box from another user' do
    sign_out @user
    sign_in @user2

    get card_url(@card)
    assert_response :redirect
  end

  test 'learn should get learn' do
    get learn_cards_url
    assert_response :success
  end

  test 'learn shows confetti when daily goal is reached' do
    @user.setting.update!(words_per_day_goal: 1)
    CardView.create!(user: @user, card: @card, success: true, viewed_at: Time.zone.now, created_at: Time.zone.now)

    get learn_cards_url

    assert_response :success
    assert_includes @response.body, 'class="confetti"'
  end

  test 'learn shows confetti only once per day' do
    @user.setting.update!(words_per_day_goal: 1)
    CardView.create!(user: @user, card: @card, success: true, viewed_at: Time.zone.now, created_at: Time.zone.now)

    get learn_cards_url
    assert_response :success
    assert_includes @response.body, 'class="confetti"'

    get learn_cards_url
    assert_response :success
    assert_not_includes @response.body, 'class="confetti"'
  end

  test 'learn should not create card view' do
    assert_no_difference('CardView.count') do
      get learn_cards_url
    end

    assert_response :success
  end

  test 'remember should create card view' do
    assert_difference('CardView.count', 1) do
      post remember_card_url(@card)
    end

    assert_redirected_to learn_cards_path
    view = CardView.order(created_at: :desc).first
    assert_equal @user, view.user
    assert_equal @card, view.card
    assert_equal true, view.success
    assert_not_nil view.viewed_at
  end

  test 'forget should create card view' do
    assert_difference('CardView.count', 1) do
      post forget_card_url(@card)
    end

    assert_redirected_to learn_cards_path
    view = CardView.order(created_at: :desc).first
    assert_equal @user, view.user
    assert_equal @card, view.card
    assert_equal false, view.success
    assert_not_nil view.viewed_at
  end

  test 'should return card that was reviewed exactly one day ago' do
    @card.update(last_reviewed_at: (1.day.ago - 10.seconds))

    get learn_cards_url
    assert_response :success

    assert_includes @response.body, @card.id.to_s
  end

  test 'should not return card that was just reviewed' do
    @card.update(last_reviewed_at: Time.current)
    due_card = Card.create!(
      word: 'due_word',
      definition: 'due_definition',
      user: @user,
      leitner_card_box: @leitner_box,
      last_reviewed_at: nil
    )

    get learn_cards_url
    assert_response :success

    assert_not_includes @response.body, @card.id.to_s
    assert_includes @response.body, due_card.id.to_s
  end

  test 'should return card that was never reviewed' do
    @card.update(last_reviewed_at: nil)

    get learn_cards_url
    assert_response :success

    assert_includes @response.body, @card.id.to_s
  end

  test 'should assign first Leitner box to new card after create' do
    # Create a LeitnerCardBox with a minimum repeat_period for the user
    min_leitner_box = LeitnerCardBox.where(user_id: @user.id).order(:repeat_period).first

    # Count the existing cards to compare after the test
    initial_card_count = Card.count

    # Post a new card creation request
    post cards_url, params: { card: { word: 'new_word', definition: 'new_definition' } }

    # Check if a new card is created
    assert_equal initial_card_count + 1, Card.count

    # Fetch the card created by this request
    new_card = @user.cards.find_by!(word: 'new_word')

    # Validate if it's assigned to the box with the minimum repeat_period
    assert_equal min_leitner_box.id, new_card.leitner_card_box_id

    # Clean up (optional)
    new_card.destroy
    min_leitner_box.destroy
  end

  test 'should update card successfully' do
    patch card_url(@card),
          params: { card: { definition: @card.definition, leitner_card_box_id: @card.leitner_card_box_id,
                            word: @card.word } }
    @card.reload

    assert @card.valid?, "Expected card to be valid after update, but got errors: #{@card.errors.full_messages.to_sentence}"
    notice = flash[:notice].with_indifferent_access

    assert_redirected_to card_url(@card)
    assert_equal 'Карточка успешно обновлена', notice[:text]
    assert_equal card_path(@card), notice[:link]
    assert_equal 'Посмотреть', notice[:link_text]

    follow_redirect!
    assert_response :success
    assert_includes @response.body, 'Карточка успешно обновлена'
    assert_includes @response.body, "href=\"#{card_path(@card)}\""
    assert_includes @response.body, 'Посмотреть'
  end

  test 'should not update invalid card' do
    patch card_url(@card), params: { card: { definition: nil, leitner_card_box_id: nil, word: nil } }
    @card.reload

    assert_response :unprocessable_entity # Or whatever your application should respond with
  end

  test 'should update card to learned true' do
    patch card_url(@card), params: { card: { learned: true } }
    @card.reload

    assert_redirected_to card_url(@card)
    assert_equal true, @card.learned
  end
end
