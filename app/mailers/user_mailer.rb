class UserMailer < Devise::Mailer
  helper :application
  include Devise::Controllers::UrlHelpers
  default template_path: 'devise/mailer'

  def confirmation_instructions(record, token, opts = {})
    with_locale(record) { super }
  end

  def reset_password_instructions(record, token, opts = {})
    with_locale(record) { super }
  end

  def unlock_instructions(record, token, opts = {})
    with_locale(record) { super }
  end

  def email_changed(record, opts = {})
    with_locale(record) { super }
  end

  def password_change(record, opts = {})
    with_locale(record) { super }
  end

  private

  def with_locale(record)
    I18n.with_locale(record.locale || I18n.default_locale) do
      yield
    end
  end
end
