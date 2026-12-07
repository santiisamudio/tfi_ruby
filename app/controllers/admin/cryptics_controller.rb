module Admin
  class CrypticsController < BaseController
    before_action :require_admin
    before_action :set_cryptic, only: %i[activate deactivate]

    def index
      @cryptics = Cryptic.all
      @cryptics = @cryptics.where(difficulty: params[:difficulty]) if params[:difficulty].present?
      @cryptics = @cryptics.where(puzzle_type: params[:puzzle_type]) if params[:puzzle_type].present?

      if params[:status] == "active"
        @cryptics = @cryptics.where(active: true)
      elsif params[:status] == "inactive"
        @cryptics = @cryptics.where(active: false)
      end

      @cryptics = @cryptics.where("author LIKE ?", "%#{ActiveRecord::Base.sanitize_sql_like(params[:origin])}%") if params[:origin].present?
      @cryptics = @cryptics.order(:difficulty, :source_id).page(params[:page]).per(PER_PAGE)

      @stats = Game.where.not(started_at: nil).group(:cryptic_id).count
      @won_stats = Game.where(status: "won").group(:cryptic_id).count
      @average_times = Game.where(status: "won")
        .where.not(started_at: nil, finished_at: nil)
        .to_a
        .group_by(&:cryptic_id)
        .transform_values do |games|
          games.sum { |game| game.finished_at - game.started_at }.to_f / games.size
        end
    end

    def activate
      @cryptic.update!(active: true)
      redirect_back_or_to admin_cryptics_path, notice: "Críptico activado."
    end

    def deactivate
      @cryptic.update!(active: false)
      redirect_back_or_to admin_cryptics_path, notice: "Críptico desactivado."
    end

    private

    def set_cryptic
      @cryptic = Cryptic.find(params[:id])
    end
  end
end
