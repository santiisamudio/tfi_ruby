module Admin
  class PlayersController < BaseController
    before_action :require_admin
    before_action :set_player, only: %i[block unblock]

    def index
      @players = Player.order(:name)

      if params[:name].present?
        name = ActiveRecord::Base.sanitize_sql_like(params[:name].strip.downcase)
        @players = @players.where("normalized_name LIKE ?", "%#{name}%")
      end

      if params[:status] == "active"
        @players = @players.not_blocked
      elsif params[:status] == "blocked"
        @players = @players.where.not(blocked_at: nil)
      end

      @players = @players.page(params[:page]).per(PER_PAGE)
    end

    def block
      @player.update!(blocked_at: Time.current)
      redirect_back_or_to admin_players_path, notice: "Jugador bloqueado correctamente."
    end

    def unblock
      @player.update!(blocked_at: nil)
      redirect_back_or_to admin_players_path, notice: "Jugador desbloqueado correctamente."
    end

    def reset_leaderboard
      LeaderboardReset.call
      redirect_to admin_players_path, notice: "La tabla de posiciones se reinició correctamente."
    end

    private

    def set_player
      @player = Player.find(params[:id])
    end
  end
end
