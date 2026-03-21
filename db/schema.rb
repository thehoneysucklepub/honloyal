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

ActiveRecord::Schema[7.2].define(version: 2026_03_20_171136) do
  create_table "audit_logs", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.integer "user_id"
    t.string "action", null: false
    t.string "resource", null: false
    t.integer "resource_id"
    t.string "ip_address"
    t.string "user_agent"
    t.text "metadata"
    t.integer "branch_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["action"], name: "index_audit_logs_on_action"
    t.index ["branch_id"], name: "index_audit_logs_on_branch_id"
    t.index ["resource", "resource_id"], name: "index_audit_logs_on_resource_and_resource_id"
    t.index ["resource"], name: "index_audit_logs_on_resource"
    t.index ["user_id"], name: "index_audit_logs_on_user_id"
  end

  create_table "branches", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "name", null: false
    t.string "address", null: false
    t.string "phone"
    t.boolean "is_active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_branches_on_name", unique: true
  end

  create_table "memberships", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "tier", default: 0, null: false
    t.integer "status", default: 0, null: false
    t.datetime "started_at"
    t.datetime "expires_at"
    t.string "paystack_subscription_code"
    t.string "paystack_customer_code"
    t.decimal "monthly_fee", precision: 10, scale: 2, default: "0.0"
    t.decimal "wings_discount", precision: 10, scale: 2, default: "27.0"
    t.boolean "founding_member", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["paystack_subscription_code"], name: "index_memberships_on_paystack_subscription_code", unique: true
    t.index ["status"], name: "index_memberships_on_status"
    t.index ["tier"], name: "index_memberships_on_tier"
    t.index ["user_id"], name: "index_memberships_on_user_id", unique: true
  end

  create_table "otp_codes", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.integer "user_id"
    t.string "code", null: false
    t.integer "code_type", default: 0, null: false
    t.datetime "expires_at", null: false
    t.boolean "used", default: false, null: false
    t.string "phone"
    t.string "email"
    t.integer "attempts", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_otp_codes_on_code"
    t.index ["email"], name: "index_otp_codes_on_email"
    t.index ["expires_at"], name: "index_otp_codes_on_expires_at"
    t.index ["phone"], name: "index_otp_codes_on_phone"
    t.index ["user_id"], name: "index_otp_codes_on_user_id"
  end

  create_table "payments", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.integer "user_id", null: false
    t.decimal "amount", precision: 10, scale: 2, null: false
    t.string "currency", default: "GHS", null: false
    t.integer "status", default: 0, null: false
    t.integer "payment_type", default: 0, null: false
    t.string "paystack_reference"
    t.string "paystack_transaction_id"
    t.integer "branch_id"
    t.text "metadata"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["branch_id"], name: "index_payments_on_branch_id"
    t.index ["payment_type"], name: "index_payments_on_payment_type"
    t.index ["paystack_reference"], name: "index_payments_on_paystack_reference", unique: true
    t.index ["paystack_transaction_id"], name: "index_payments_on_paystack_transaction_id", unique: true
    t.index ["status"], name: "index_payments_on_status"
    t.index ["user_id"], name: "index_payments_on_user_id"
  end

  create_table "points", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "branch_id", null: false
    t.integer "points", default: 0, null: false
    t.integer "transaction_type", default: 0, null: false
    t.string "description"
    t.string "reference"
    t.integer "awarded_by"
    t.decimal "spend_amount", precision: 10, scale: 2
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["awarded_by"], name: "index_points_on_awarded_by"
    t.index ["branch_id"], name: "index_points_on_branch_id"
    t.index ["reference"], name: "index_points_on_reference", unique: true
    t.index ["transaction_type"], name: "index_points_on_transaction_type"
    t.index ["user_id"], name: "index_points_on_user_id"
  end

  create_table "qr_codes", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "token", null: false
    t.datetime "expires_at", null: false
    t.boolean "used", default: false, null: false
    t.datetime "used_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["expires_at"], name: "index_qr_codes_on_expires_at"
    t.index ["token"], name: "index_qr_codes_on_token", unique: true
    t.index ["user_id"], name: "index_qr_codes_on_user_id"
  end

  create_table "redemptions", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "reward_id", null: false
    t.integer "branch_id", null: false
    t.integer "points_spent", null: false
    t.integer "status", default: 0, null: false
    t.integer "redeemed_by"
    t.datetime "redeemed_at"
    t.string "reference"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["branch_id"], name: "index_redemptions_on_branch_id"
    t.index ["reference"], name: "index_redemptions_on_reference", unique: true
    t.index ["reward_id"], name: "index_redemptions_on_reward_id"
    t.index ["status"], name: "index_redemptions_on_status"
    t.index ["user_id"], name: "index_redemptions_on_user_id"
  end

  create_table "refresh_tokens", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "token", null: false
    t.datetime "expires_at", null: false
    t.boolean "revoked", default: false, null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["expires_at"], name: "index_refresh_tokens_on_expires_at"
    t.index ["revoked"], name: "index_refresh_tokens_on_revoked"
    t.index ["token"], name: "index_refresh_tokens_on_token", unique: true
    t.index ["user_id"], name: "index_refresh_tokens_on_user_id"
  end

  create_table "rewards", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "name", null: false
    t.string "description"
    t.integer "points_required", null: false
    t.boolean "is_active", default: true, null: false
    t.integer "reward_type", default: 0, null: false
    t.integer "stock_limit"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["is_active"], name: "index_rewards_on_is_active"
    t.index ["name"], name: "index_rewards_on_name", unique: true
    t.index ["points_required"], name: "index_rewards_on_points_required"
  end

  create_table "users", charset: "utf8mb4", collation: "utf8mb4_0900_ai_ci", force: :cascade do |t|
    t.string "email"
    t.string "phone"
    t.string "password_digest", null: false
    t.string "first_name", null: false
    t.string "last_name", null: false
    t.integer "role", default: 0, null: false
    t.boolean "is_active", default: true, null: false
    t.integer "branch_id"
    t.string "otp_secret"
    t.boolean "phone_verified", default: false, null: false
    t.boolean "email_verified", default: false, null: false
    t.string "member_number"
    t.string "profile_photo"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "preferred_branch_id"
    t.index ["branch_id"], name: "index_users_on_branch_id"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["member_number"], name: "index_users_on_member_number", unique: true
    t.index ["phone"], name: "index_users_on_phone", unique: true
    t.index ["role"], name: "index_users_on_role"
  end
end
