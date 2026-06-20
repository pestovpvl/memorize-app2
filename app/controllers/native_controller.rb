class NativeController < ApplicationController
  skip_before_action :authenticate_user!, only: :android_path_configuration
  skip_before_action :set_locale, only: :android_path_configuration
  skip_before_action :memory_systems, only: :android_path_configuration

  def android_path_configuration
    render json: {
      settings: {},
      rules: [
        {
          patterns: [".*"],
          properties: {
            context: "default",
            uri: "hotwire://fragment/web/no_toolbar",
            pull_to_refresh_enabled: true
          }
        },
        {
          patterns: ["/users/sign_in$", "/users/sign_up$"],
          properties: {
            context: "modal",
            uri: "hotwire://fragment/web/modal/sheet",
            pull_to_refresh_enabled: false
          }
        },
        {
          patterns: ["/cards/new$"],
          properties: {
            context: "modal",
            uri: "hotwire://fragment/web/modal/sheet",
            pull_to_refresh_enabled: false
          }
        }
      ]
    }
  end
end
