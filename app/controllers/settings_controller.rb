class SettingsController < ApplicationController
  before_action :ensure_setting_has_a_user, only: %i[edit update]

  def edit
    @time_zones = ActiveSupport::TimeZone::MAPPING.keys.sort
  end

  def update
    if @setting.update(setting_params)
      redirect_to edit_setting_path, notice: 'Settings updated successfully'
    else
      render :edit
    end
  end

  private

  def setting_params
    params.require(:setting).permit(:auto_play_word_sound, :words_per_day_goal, :time_zone)
  end

  def ensure_setting_has_a_user
    @setting = current_user.setting || current_user.build_setting
    return if @setting.persisted?

    if Setting.create!(user: current_user)
      @setting = current_user.setting
    else
      redirect_to edit_setting_path, alert: 'There was an error creating your settings.'
    end
  end
end
