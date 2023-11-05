require 'test_helper'

class SettingsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    sign_in @user
    @setting = @user.setting
  end

  test 'should get edit' do
    get edit_setting_url(@setting)
    assert_response :success
  end

  test 'should update setting' do
    patch setting_url(@setting), params: { setting: { auto_play_word_sound: true } }
    assert_redirected_to edit_setting_path
    @setting.reload
    assert @setting.auto_play_word_sound
  end
end
