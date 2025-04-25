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

ActiveRecord::Schema[8.0].define(version: 2025_04_25_135514) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "card_reviews", force: :cascade do |t|
    t.integer "card_id", null: false
    t.boolean "success", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["card_id"], name: "index_card_reviews_on_card_id"
  end

  create_table "card_views", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "card_id", null: false
    t.datetime "viewed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["card_id"], name: "index_card_views_on_card_id"
    t.index ["user_id"], name: "index_card_views_on_user_id"
  end

  create_table "cards", force: :cascade do |t|
    t.string "word"
    t.text "definition"
    t.integer "leitner_card_box_id"
    t.integer "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "last_reviewed_at"
    t.boolean "learned", default: false
    t.integer "show_count", default: 0
    t.index ["leitner_card_box_id"], name: "index_cards_on_leitner_card_box_id"
    t.index ["user_id"], name: "index_cards_on_user_id"
  end

  create_table "leitner_card_boxes", force: :cascade do |t|
    t.integer "repeat_period"
    t.integer "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_leitner_card_boxes_on_user_id"
  end

  create_table "settings", force: :cascade do |t|
    t.integer "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "auto_play_word_sound"
    t.string "time_zone"
    t.integer "words_per_day_goal"
    t.index ["user_id"], name: "index_settings_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "card_reviews", "cards"
  add_foreign_key "card_views", "cards"
  add_foreign_key "card_views", "users"
  add_foreign_key "cards", "leitner_card_boxes"
  add_foreign_key "cards", "users"
  add_foreign_key "leitner_card_boxes", "users"
  add_foreign_key "settings", "users"
end
