module Admin
    class BaseController < ApplicationController
      PER_PAGE = 20

      layout "admin"
      before_action :require_admin_or_editor
    end
end
