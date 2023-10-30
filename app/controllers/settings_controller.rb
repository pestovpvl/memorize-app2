class SettingsController < ApplicationController
  def edit
    # Load the current user's settings, assuming you have a current_user method
    @user = current_user
  end

  def update
    # Update settings logic here
    @user = current_user
    if @user.update(user_params)
      redirect_to edit_setting_path, notice: 'Settings updated successfully'
    else
      render :edit
    end
  end

  private

  def user_params
    params.require(:user).permit(:name, :email, :etc)
  end
end