module Admin
  class ScoreTypesController < BaseController
    before_action :set_score_types

    def index
    end

    def update
      ScoreType.transaction do
        score_type_params.each do |id, attributes|
          score_type = ScoreType.find(id)
          score_type.update!(attributes)
        end
        difficulty_setting_params.each do |id, attributes|
          difficulty_setting = DifficultySetting.find(id)
          difficulty_setting.update!(attributes)
        end
      end

      redirect_to admin_score_types_path, notice: "Puntajes y multiplicadores actualizados."
    rescue ActiveRecord::RecordInvalid => error
      flash.now[:alert] = error.record.errors.full_messages.to_sentence
      render :index, status: :unprocessable_entity
    end

    private

    def set_score_types
      @score_types = ScoreType.order(:name)
      @difficulty_settings = DifficultySetting.in_order_of(:name, Cryptic::DIFFICULTIES)
    end

    def score_type_params
      params.expect(score_types: [ [ :points ] ])
    end

    def difficulty_setting_params
      params.expect(difficulty_settings: [ [ :multiplier ] ])
    end
  end
end
