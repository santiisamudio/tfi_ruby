module Admin
  class SettingsController < BaseController
    before_action :require_admin

    def edit
      @setting = AppSetting.first_or_create!
    end

    def update
      @setting = AppSetting.first_or_create!

      if @setting.update(setting_params)
        redirect_to edit_admin_settings_path, notice: "Configuración actualizada correctamente."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    private

    def setting_params
      params.require(:app_setting).permit(:source_url, :welcome_text)
    end
  end
end
