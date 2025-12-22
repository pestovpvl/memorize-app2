class HealthController < ApplicationController
  skip_before_action :authenticate_user!
  skip_before_action :set_locale, :memory_systems

  def show
    ActiveRecord::Base.connection_pool.with_connection { |conn| conn.execute("SELECT 1") }
    render plain: "ok", status: :ok
  rescue StandardError => e
    Rails.logger&.error("Health check failed: #{e.class}: #{e.message}")
    render plain: "database unavailable", status: :service_unavailable
  end
end
