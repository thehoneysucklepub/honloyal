Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      # Auth
      scope :auth do
        post "register",    to: "auth#register"
        post "login",       to: "auth#login"
        post "logout",      to: "auth#logout"
        post "refresh",     to: "auth#refresh"
        post "send_otp",    to: "auth#send_otp"
        post "verify_otp",  to: "auth#verify_otp"
        get "branches",     to: "auth#branches"
        get  "me",          to: "auth#me"
      end

      # Customer
      scope :customer do
        get  "profile",         to: "customers#profile"
        put  "profile",         to: "customers#update_profile"
        get  "points",          to: "customers#points"
        get  "card",            to: "customers#digital_card"
        post "qr_code",         to: "customers#generate_qr"
        get  "redemptions",     to: "customers#redemptions"
        get  "rewards",         to: "customers#available_rewards"
      end

      # Membership
      scope :membership do
        get  "status",          to: "memberships#status"
        post "subscribe",       to: "memberships#subscribe"
        post "cancel",          to: "memberships#cancel"
        post "webhook",         to: "memberships#webhook"
      end

      # Staff
      scope :staff do
        post "award_points",    to: "staff#award_points"
        post "scan_qr",         to: "staff#scan_qr"
        get  "lookup",          to: "staff#lookup_customer"
        post "redeem",          to: "staff#process_redemption"
      end

      # Branch Manager
      scope :manager do
        get  "dashboard",       to: "manager#dashboard"
        get  "members",         to: "manager#members"
        get  "transactions",    to: "manager#transactions"
        get  "staff",           to: "manager#staff_list"
        post "staff",           to: "manager#create_staff"
      end

      # Super Admin
      scope :admin do
        get  "dashboard",       to: "admin#dashboard"
        get  "branches",        to: "admin#branches"
        post "branches",        to: "admin#create_branch"
        put  "branches/:id",    to: "admin#update_branch"
        get  "members",         to: "admin#all_members"
        get  "staff",           to: "admin#all_staff"
        post "staff",           to: "admin#create_staff"
        put  "staff/:id",       to: "admin#update_staff"
        get  "rewards",         to: "admin#rewards"
        post "rewards",         to: "admin#create_reward"
        put  "rewards/:id",     to: "admin#update_reward"
        get  "analytics",       to: "admin#analytics"
        get  "audit_logs",      to: "admin#audit_logs"
      end
    end
  end
end