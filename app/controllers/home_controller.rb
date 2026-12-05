class HomeController < ApplicationController
  allow_unauthenticated_access

  def index
    player = current_player
    @open_game = player.games.open.first if player && !player.blocked?
  end
end
