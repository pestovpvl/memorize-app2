class ApplicationController < ActionController::Base
  protect_from_forgery with: :exception
  before_action :authenticate_user!
  before_action :set_locale, :memory_systems

  private

  def memory_systems
    memory_systems = {
      'Leitner System' => 'Система Лейтнера — это широко используемый метод эффективного использования карточек для запоминания, который был предложен немецким научным журналистом Себастьяном Лейтнером в 1970-х годах. Это простая реализация принципа интервального повторения, где карточки просматриваются с возрастающими интервалами.'
    }
    @memory_systems = memory_systems
  end

  def set_locale
    if user_signed_in? && current_user.locale.present?
      I18n.locale = current_user.locale
    else
      I18n.locale = params[:locale] || extract_locale_from_accept_language_header || I18n.default_locale
    end
    
    # Update user's locale preference if they're signed in and locale is explicitly set
    # Using update_column to avoid triggering validations/callbacks and requiring password
    if user_signed_in? && params[:locale].present? && current_user.locale != params[:locale]
      current_user.update_column(:locale, params[:locale])
    end
  end

  def extract_locale_from_accept_language_header
    return nil unless request.env['HTTP_ACCEPT_LANGUAGE']
    
    locale = request.env['HTTP_ACCEPT_LANGUAGE'].scan(/^[a-z]{2}/i).first
    I18n.available_locales.map(&:to_s).include?(locale) ? locale : nil
  end
end
