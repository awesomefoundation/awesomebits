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

ActiveRecord::Schema[7.2].define(version: 2026_12_25_041358) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "accepted_projects", id: :serial, force: :cascade do |t|
    t.string "title", limit: 255, null: false
    t.string "url", limit: 255
    t.string "status", limit: 255, null: false
    t.date "funded_at", null: false
    t.integer "chapter_id"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.text "description", null: false
    t.string "photo_file_name", limit: 255
    t.string "photo_content_type", limit: 255
    t.integer "photo_file_size"
    t.datetime "photo_updated_at", precision: nil
    t.index ["chapter_id", "status", "funded_at"], name: "index_projects_on_chapter_id_and_status_and_funded_at"
  end

  create_table "chapters", id: :serial, force: :cascade do |t|
    t.string "name", limit: 255
    t.text "description"
    t.string "twitter_url", limit: 255
    t.string "facebook_url", limit: 255
    t.string "blog_url", limit: 255
    t.string "rss_feed_url", limit: 255
    t.string "extra_question_1", limit: 255
    t.string "extra_question_2", limit: 255
    t.string "extra_question_3", limit: 255
    t.string "country", limit: 255
    t.string "slug", limit: 255, null: false
    t.string "email_address", limit: 255
    t.string "time_zone", limit: 50
    t.datetime "inactive_at", precision: nil
    t.string "locale", limit: 255, default: "en", null: false
    t.text "submission_response_email"
    t.boolean "hide_trustees", default: false, null: false
    t.string "instagram_url", limit: 255
    t.text "application_intro"
    t.index ["slug"], name: "index_chapters_on_slug", unique: true
  end

  create_table "comments", force: :cascade do |t|
    t.integer "user_id"
    t.integer "project_id"
    t.integer "viewable_chapter_id"
    t.text "body"
    t.string "viewable_by", null: false
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["viewable_by"], name: "index_comments_on_viewable_by"
  end

  create_table "invitations", id: :serial, force: :cascade do |t|
    t.string "email", limit: 255, null: false
    t.integer "chapter_id"
    t.integer "invitee_id"
    t.integer "inviter_id"
    t.boolean "accepted", default: false, null: false
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.string "first_name", limit: 255
    t.string "last_name", limit: 255
    t.string "role_name", default: "trustee", null: false
    t.index ["email", "chapter_id"], name: "index_invitations_on_email_and_chapter_id", unique: true
    t.index ["invitee_id"], name: "index_invitations_on_invitee_id"
    t.index ["inviter_id"], name: "index_invitations_on_inviter_id"
  end

  create_table "photos", id: :serial, force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.text "image_file_name"
    t.string "image_content_type", limit: 255
    t.integer "image_file_size"
    t.datetime "image_updated_at", precision: nil
    t.integer "project_id"
    t.integer "sort_order", default: 9999, null: false
    t.text "direct_upload_url"
    t.jsonb "image_data"
    t.text "caption"
    t.index ["project_id"], name: "index_photos_on_project_id"
    t.index ["sort_order"], name: "index_photos_on_sort_order"
  end

  create_table "project_moderations", force: :cascade do |t|
    t.bigint "project_id", null: false
    t.string "status", default: "unreviewed", null: false
    t.string "moderation_type", default: "spam", null: false
    t.jsonb "signals", default: {}, null: false
    t.bigint "reviewed_by_id"
    t.datetime "reviewed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["moderation_type"], name: "index_project_moderations_on_moderation_type"
    t.index ["project_id"], name: "index_project_moderations_on_project_id"
    t.index ["reviewed_by_id"], name: "index_project_moderations_on_reviewed_by_id"
    t.index ["signals"], name: "index_project_moderations_on_signals", using: :gin
    t.index ["status"], name: "index_project_moderations_on_status"
  end

  create_table "projects", id: :serial, force: :cascade do |t|
    t.string "name", limit: 255
    t.string "url", limit: 255
    t.string "email", limit: 255
    t.string "phone", limit: 255
    t.text "about_me"
    t.integer "chapter_id"
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.text "about_project"
    t.string "title", limit: 255
    t.date "funded_on"
    t.string "extra_question_1", limit: 255
    t.string "extra_question_2", limit: 255
    t.string "extra_question_3", limit: 255
    t.text "extra_answer_1"
    t.text "extra_answer_2"
    t.text "extra_answer_3"
    t.string "rss_feed_url", limit: 255
    t.text "use_for_money"
    t.text "funded_description"
    t.string "hidden_reason", limit: 255
    t.integer "hidden_by_user_id"
    t.datetime "hidden_at", precision: nil
    t.jsonb "metadata", default: {}
    t.index "to_tsvector('english'::regconfig, (email)::text)", name: "index_projects_on_to_tsvector_english_email", using: :gin
    t.index "to_tsvector('english'::regconfig, (name)::text)", name: "index_projects_to_tsvector_on_name", using: :gin
    t.index "to_tsvector('english'::regconfig, (title)::text)", name: "index_projects_to_tsvector_on_title", using: :gin
    t.index "to_tsvector('english'::regconfig, (url)::text)", name: "index_projects_on_to_tsvector_english_url", using: :gin
    t.index "to_tsvector('english'::regconfig, about_me)", name: "index_projects_to_tsvector_on_about_me", using: :gin
    t.index "to_tsvector('english'::regconfig, about_project)", name: "index_projects_to_tsvector_on_about_project", using: :gin
    t.index "to_tsvector('english'::regconfig, extra_answer_1)", name: "index_projects_to_tsvector_on_extra_answer_1", using: :gin
    t.index "to_tsvector('english'::regconfig, extra_answer_2)", name: "index_projects_to_tsvector_on_extra_answer_2", using: :gin
    t.index "to_tsvector('english'::regconfig, extra_answer_3)", name: "index_projects_to_tsvector_on_extra_answer_3", using: :gin
    t.index "to_tsvector('english'::regconfig, funded_description)", name: "index_projects_on_to_tsvector_english_funded_description", using: :gin
    t.index "to_tsvector('english'::regconfig, use_for_money)", name: "index_projects_to_tsvector_on_use_for_money", using: :gin
    t.index ["chapter_id", "created_at"], name: "index_projects_on_chapter_id_and_created_at", include: ["id"]
    t.index ["chapter_id"], name: "index_submissions_on_chapter_id"
    t.index ["funded_on"], name: "index_projects_on_funded_on"
    t.index ["metadata"], name: "index_projects_on_metadata", using: :gin
  end

  create_table "roles", id: :serial, force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "chapter_id", null: false
    t.string "name", limit: 255, default: "trustee", null: false
    t.index ["user_id", "chapter_id"], name: "index_roles_on_user_id_and_chapter_id", unique: true
  end

  create_table "users", id: :serial, force: :cascade do |t|
    t.string "email", limit: 255
    t.string "encrypted_password", limit: 128
    t.string "salt", limit: 128
    t.boolean "active", default: true
    t.boolean "admin", default: false
    t.string "first_name", limit: 255, null: false
    t.string "last_name", limit: 255, null: false
    t.text "bio"
    t.string "url", limit: 255
    t.datetime "created_at", precision: nil
    t.datetime "updated_at", precision: nil
    t.string "confirmation_token", limit: 128
    t.string "remember_token", limit: 128
    t.integer "last_viewed_chapter_id"
    t.index ["email"], name: "index_users_on_email"
    t.index ["remember_token"], name: "index_users_on_remember_token"
  end

  create_table "votes", id: :serial, force: :cascade do |t|
    t.integer "user_id"
    t.integer "project_id"
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.bigint "chapter_id"
    t.index ["chapter_id"], name: "index_votes_on_chapter_id"
    t.index ["user_id", "project_id"], name: "index_votes_on_user_id_and_project_id", unique: true
  end

  add_foreign_key "project_moderations", "projects"
  add_foreign_key "project_moderations", "users", column: "reviewed_by_id"
end
