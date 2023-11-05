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
    I18n.locale = params[:locale] || I18n.default_locale
  end
end
