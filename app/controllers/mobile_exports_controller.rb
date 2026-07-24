class MobileExportsController < ApplicationController
  def show
    payload = MobileExportService.new(current_user).call
    filename = "memorize-rails-#{Time.current.to_date.iso8601}.json"

    send_data(
      JSON.pretty_generate(payload),
      filename:,
      type: "application/json",
      disposition: "attachment"
    )
  end
end
