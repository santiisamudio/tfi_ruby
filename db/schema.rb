# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_07_190958) do
  create_table "app_settings", force: :cascade do |t|
    t.string "source_url", default: "https://ecorrons.github.io/cryptics-api/v1/cryptics.json", null: false
    t.text "welcome_text"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "leaderboard_reset_at"
  end

  create_table "catalog_syncs", force: :cascade do |t|
    t.integer "user_id"
    t.string "source_url", null: false
    t.string "version"
    t.string "status", null: false
    t.integer "created_count", default: 0, null: false
    t.integer "updated_count", default: 0, null: false
    t.integer "deactivated_count", default: 0, null: false
    t.integer "rejected_count", default: 0, null: false
    t.json "error_details", default: [], null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_catalog_syncs_on_user_id"
    t.check_constraint "CASE WHEN json_valid(error_details) THEN json_type(error_details) = 'array' ELSE 0 END", name: "catalog_syncs_error_details_array"
    t.check_constraint "created_count >= 0", name: "catalog_syncs_created_count_not_negative"
    t.check_constraint "deactivated_count >= 0", name: "catalog_syncs_deactivated_count_not_negative"
    t.check_constraint "length(trim(source_url)) > 0", name: "catalog_syncs_source_url_not_empty"
    t.check_constraint "rejected_count >= 0", name: "catalog_syncs_rejected_count_not_negative"
    t.check_constraint "status = 'failed' OR (version IS NOT NULL AND length(trim(version)) > 0)", name: "catalog_syncs_completed_version"
    t.check_constraint "status IN ('success', 'unchanged', 'failed')", name: "catalog_syncs_status_allowed"
    t.check_constraint "updated_count >= 0", name: "catalog_syncs_updated_count_not_negative"
  end

  create_table "cryptics", force: :cascade do |t|
    t.string "source_id", null: false
    t.text "clue", null: false
    t.string "enumeration", null: false
    t.string "answer", null: false
    t.json "definitions", null: false
    t.json "indicators", null: false
    t.json "material", null: false
    t.string "puzzle_type", null: false
    t.string "difficulty", null: false
    t.text "hint"
    t.text "explanation"
    t.string "author"
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["source_id"], name: "index_cryptics_on_source_id", unique: true
    t.check_constraint "CASE WHEN json_valid(definitions) THEN json_type(definitions) = 'array' ELSE 0 END", name: "cryptics_definitions_array"
    t.check_constraint "CASE WHEN json_valid(indicators) THEN json_type(indicators) = 'array' ELSE 0 END", name: "cryptics_indicators_array"
    t.check_constraint "CASE WHEN json_valid(material) THEN json_type(material) = 'array' ELSE 0 END", name: "cryptics_material_array"
    t.check_constraint "active IN (0, 1)", name: "cryptics_active_boolean"
    t.check_constraint "difficulty IN ('facil', 'medio', 'avanzado')", name: "cryptics_difficulty_allowed"
    t.check_constraint "length(trim(answer)) > 0", name: "cryptics_answer_not_empty"
    t.check_constraint "length(trim(clue)) > 0", name: "cryptics_clue_not_empty"
    t.check_constraint "length(trim(enumeration)) > 0", name: "cryptics_enumeration_not_empty"
    t.check_constraint "length(trim(source_id)) > 0", name: "cryptics_source_id_not_empty"
    t.check_constraint "puzzle_type != 'doble_definicion' OR json_array_length(definitions) = 2", name: "cryptics_double_definition_count"
    t.check_constraint "puzzle_type IN ('anagrama', 'oculta', 'charada', 'contenedor', 'inversion', 'supresion', 'homofono', 'doble_definicion', 'iniciales', 'finales', 'sustitucion', 'simbolos', 'combinada')", name: "cryptics_puzzle_type_allowed"
  end

  create_table "daily_challenges", force: :cascade do |t|
    t.date "date", null: false
    t.integer "cryptic_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["cryptic_id"], name: "index_daily_challenges_on_cryptic_id", unique: true
    t.index ["date"], name: "index_daily_challenges_on_date", unique: true
    t.index ["id", "cryptic_id"], name: "index_daily_challenges_on_id_and_cryptic_id", unique: true
  end

  create_table "difficulty_settings", force: :cascade do |t|
    t.string "name", null: false
    t.decimal "multiplier", precision: 8, scale: 2, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_difficulty_settings_on_name", unique: true
    t.check_constraint "multiplier > 0 AND multiplier <= 5", name: "difficulty_settings_multiplier_range"
    t.check_constraint "name IN ('facil', 'medio', 'avanzado')", name: "difficulty_settings_name_allowed"
  end

  create_table "games", force: :cascade do |t|
    t.integer "player_id", null: false
    t.integer "cryptic_id", null: false
    t.integer "daily_challenge_id"
    t.string "status", default: "pending", null: false
    t.integer "attempts_count", default: 0, null: false
    t.integer "hints_count", default: 0, null: false
    t.datetime "started_at"
    t.datetime "finished_at"
    t.integer "points"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["cryptic_id"], name: "index_games_on_cryptic_id"
    t.index ["daily_challenge_id"], name: "index_games_on_daily_challenge_id"
    t.index ["player_id", "cryptic_id"], name: "index_games_one_started_per_cryptic", unique: true, where: "started_at IS NOT NULL"
    t.index ["player_id", "daily_challenge_id"], name: "index_games_one_daily_per_player", unique: true, where: "daily_challenge_id IS NOT NULL"
    t.index ["player_id"], name: "index_games_on_player_id"
    t.index ["player_id"], name: "index_games_one_open_per_player", unique: true, where: "status IN ('pending', 'in_progress')"
    t.check_constraint "(status = 'pending' AND started_at IS NULL AND finished_at IS NULL AND points IS NULL AND attempts_count = 0 AND hints_count = 0) OR (status = 'in_progress' AND started_at IS NOT NULL AND finished_at IS NULL AND points IS NULL AND attempts_count < 5) OR (status = 'won' AND started_at IS NOT NULL AND finished_at IS NOT NULL AND points IS NOT NULL AND points >= 10 AND attempts_count >= 1) OR (status = 'lost' AND started_at IS NOT NULL AND finished_at IS NOT NULL AND points IS NOT NULL AND points = 0 AND attempts_count = 5) OR (status = 'surrendered' AND started_at IS NOT NULL AND finished_at IS NOT NULL AND points IS NOT NULL AND points = 0 AND attempts_count < 5) OR (status = 'expired' AND daily_challenge_id IS NOT NULL AND finished_at IS NOT NULL AND points IS NOT NULL AND points = 0 AND (started_at IS NOT NULL OR (attempts_count = 0 AND hints_count = 0)))", name: "games_state_consistency"
    t.check_constraint "attempts_count BETWEEN 0 AND 5", name: "games_attempts_range"
    t.check_constraint "hints_count BETWEEN 0 AND 4", name: "games_hints_range"
    t.check_constraint "started_at IS NULL OR finished_at IS NULL OR finished_at >= started_at", name: "games_timestamp_order"
  end

  create_table "players", force: :cascade do |t|
    t.string "name", null: false
    t.string "normalized_name", null: false
    t.string "token", null: false
    t.datetime "blocked_at"
    t.integer "current_streak", default: 0, null: false
    t.integer "best_streak", default: 0, null: false
    t.date "last_streak_on"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "score", default: 0, null: false
    t.integer "leaderboard_current_streak", default: 0, null: false
    t.integer "leaderboard_best_streak", default: 0, null: false
    t.date "leaderboard_last_streak_on"
    t.index ["normalized_name"], name: "index_players_on_normalized_name", unique: true
    t.index ["token"], name: "index_players_on_token", unique: true
    t.check_constraint "best_streak >= current_streak", name: "players_best_streak_at_least_current"
    t.check_constraint "current_streak >= 0", name: "players_current_streak_not_negative"
    t.check_constraint "length(name) BETWEEN 3 AND 20", name: "players_name_length"
    t.check_constraint "name = trim(name)", name: "players_name_trimmed"
  end

  create_table "score_types", force: :cascade do |t|
    t.string "name", null: false
    t.integer "points", default: 100, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_score_types_on_name", unique: true
    t.check_constraint "name IN ('anagrama', 'oculta', 'charada', 'contenedor', 'inversion', 'supresion', 'homofono', 'doble_definicion', 'iniciales', 'finales', 'sustitucion', 'simbolos', 'combinada')", name: "score_types_name_allowed"
    t.check_constraint "points BETWEEN 10 AND 1000", name: "score_types_points_range"
  end

  create_table "sessions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "role", default: "editor", null: false
    t.boolean "active", default: true, null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
    t.check_constraint "role IN ('admin', 'editor')", name: "users_role_allowed"
  end

  add_foreign_key "catalog_syncs", "users"
  add_foreign_key "daily_challenges", "cryptics"
  add_foreign_key "games", "cryptics"
  add_foreign_key "games", "daily_challenges", column: ["daily_challenge_id", "cryptic_id"], primary_key: ["id", "cryptic_id"]
  add_foreign_key "games", "players"
  add_foreign_key "sessions", "users"
end
