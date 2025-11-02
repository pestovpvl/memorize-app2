require "test_helper"

class UserMailerTest < ActionMailer::TestCase
  setup do
    @user_en = User.new(email: 'test_en@example.com', locale: 'en')
    @user_ru = User.new(email: 'test_ru@example.com', locale: 'ru')
    @token = 'test_token'
  end

  test "reset password email respects user locale for English" do
    I18n.with_locale(:en) do
      email = UserMailer.reset_password_instructions(@user_en, @token)
      
      assert_match "Hello test_en@example.com", email.body.encoded
      assert_match "Change my password", email.body.encoded
      assert_match "If you didn't request this", email.body.encoded
    end
  end

  test "reset password email respects user locale for Russian" do
    I18n.with_locale(:ru) do
      email = UserMailer.reset_password_instructions(@user_ru, @token)
      
      assert_match "Здравствуйте test_ru@example.com", email.body.encoded
      assert_match "Изменить мой пароль", email.body.encoded
      assert_match "Если вы не запрашивали это", email.body.encoded
    end
  end

  test "email changed notification respects user locale for English" do
    @user_en.email = 'new_email@example.com'
    I18n.with_locale(:en) do
      email = UserMailer.email_changed(@user_en)
      
      assert_match "Hello", email.body.encoded
      assert_match "We're contacting you to notify you that your email has been changed", email.body.encoded
    end
  end

  test "email changed notification respects user locale for Russian" do
    @user_ru.email = 'new_email@example.com'
    I18n.with_locale(:ru) do
      email = UserMailer.email_changed(@user_ru)
      
      assert_match "Здравствуйте", email.body.encoded
      assert_match "Мы связываемся с вами, чтобы сообщить", email.body.encoded
    end
  end

  test "password change notification respects user locale for English" do
    I18n.with_locale(:en) do
      email = UserMailer.password_change(@user_en)
      
      assert_match "Hello test_en@example.com", email.body.encoded
      assert_match "We're contacting you to notify you that your password has been changed", email.body.encoded
    end
  end

  test "password change notification respects user locale for Russian" do
    I18n.with_locale(:ru) do
      email = UserMailer.password_change(@user_ru)
      
      assert_match "Здравствуйте test_ru@example.com", email.body.encoded
      assert_match "Мы обращаемся к вам с уведомлением о том, что ваш пароль был изменен", email.body.encoded
    end
  end
end
