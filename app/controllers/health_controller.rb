class HealthController < ApplicationController
  skip_before_action :authenticate_user!
  skip_before_action :set_locale, :memory_systems

  def show
    render plain: "ok", status: :ok
  end
end
