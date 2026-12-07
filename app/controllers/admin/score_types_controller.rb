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
      end

      redirect_to admin_score_types_path, notice: "Puntajes y multiplicadores actualizados."
    rescue ActiveRecord::RecordInvalid => error
      flash.now[:alert] = error.record.errors.full_messages.to_sentence
      render :index, status: :unprocessable_entity
    end

    private

    def set_score_types
      @score_types = ScoreType.order(:name)
    end

    def score_type_params
      params.require(:score_types).to_unsafe_h.transform_values do |attributes|
        attributes.slice("points", "multiplier")
      end
    end
  end
end
