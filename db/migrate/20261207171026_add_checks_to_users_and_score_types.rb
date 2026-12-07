class AddChecksToUsersAndScoreTypes < ActiveRecord::Migration[8.1]
  def change
    add_check_constraint :users, "role IN ('admin', 'editor')", name: "users_role_allowed"
    add_check_constraint :score_types, "points BETWEEN 10 AND 1000", name: "score_types_points_range"
    add_check_constraint :score_types, "name IN ('anagrama', 'oculta', 'charada', 'contenedor', 'inversion', 'supresion', 'homofono', 'doble_definicion', 'iniciales', 'finales', 'sustitucion', 'simbolos', 'combinada')", name: "score_types_name_allowed"
  end
end
