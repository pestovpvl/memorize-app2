require "test_helper"
require "cgi"

class UserMailerTest < ActionMailer::TestCase
  setup do
    @user_en = users(:one)
    @user_ru = users(:two)
    @user_en.update!(locale: 'en')
    @user_ru.update!(locale: 'ru')
    @token = 'test_token'
    Devise.add_mapping(:user, {}) unless Devise.mappings[:user]
  end

  test "reset password email respects user locale for English" do
    I18n.with_locale(:en) do
      email = UserMailer.reset_password_instructions(@user_en, @token)
      body = CGI.unescapeHTML(email.body.encoded)

      assert_match "Hello #{@user_en.email}", body
      assert_match "Change my password", body
      assert_match "If you didn't request this", body
    end
  end

  test "reset password email respects user locale for Russian" do
    I18n.with_locale(:ru) do
      email = UserMailer.reset_password_instructions(@user_ru, @token)
      body = CGI.unescapeHTML(email.body.encoded)

      assert_match "Здравствуйте #{@user_ru.email}", body
      assert_match "Изменить мой пароль", body
      assert_match "Если вы не запрашивали это", body
    end
  end

  test "email changed notification respects user locale for English" do
    @user_en.update!(email: 'new_email@example.com')
    I18n.with_locale(:en) do
      email = UserMailer.email_changed(@user_en)
      body = CGI.unescapeHTML(email.body.encoded)

      assert_match "Hello", body
      assert_match "We're contacting you to notify you that your email has been changed", body
    end
  end

  test "email changed notification respects user locale for Russian" do
    @user_ru.update!(email: 'new_email@example.com')
    I18n.with_locale(:ru) do
      email = UserMailer.email_changed(@user_ru)
      body = CGI.unescapeHTML(email.body.encoded)

      assert_match "Здравствуйте", body
      assert_match "Мы связываемся с вами, чтобы сообщить", body
    end
  end

  test "password change notification respects user locale for English" do
    I18n.with_locale(:en) do
      email = UserMailer.password_change(@user_en)
      body = CGI.unescapeHTML(email.body.encoded)

      assert_match "Hello #{@user_en.email}", body
      assert_match "We're contacting you to notify you that your password has been changed", body
    end
  end

  test "password change notification respects user locale for Russian" do
    I18n.with_locale(:ru) do
      email = UserMailer.password_change(@user_ru)
      body = CGI.unescapeHTML(email.body.encoded)

      assert_match "Здравствуйте #{@user_ru.email}", body
      assert_match "Мы обращаемся к вам с уведомлением о том, что ваш пароль был изменен", body
    end
  end
end
