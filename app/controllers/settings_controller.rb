class SettingsController < ApplicationController
  def edit
    unless current_user.setting
      if Setting.create!(user: current_user)
        
      else
        redirect_to edit_setting_path, notice: 'Error'
      end
    end
    @setting = current_user.setting
  end

  def update
    # Update settings logic here
    @setting = current_user.setting
    if @setting.update(setting_params)
      redirect_to edit_setting_path, notice: 'Settings updated successfully'
    else
      render :edit
    end
  end

  private

  def setting_params
    params.require(:setting).permit(:auto_play_word_sound)
  end
end