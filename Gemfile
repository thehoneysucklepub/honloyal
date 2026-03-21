source "https://rubygems.org"
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

ruby "3.2.10"

gem "rails", "~> 7.2.3"
gem "mysql2", "~> 0.5"
gem "puma", "~> 6.4"
gem "bootsnap", require: false

# Auth & Security
gem "bcrypt", "~> 3.1.22"
gem "jwt", "~> 2.8"
gem "rack-cors"
gem "rack-attack"

# OTP (for phone login + rotating QR codes)
gem "rotp", "~> 6.3"

# Paystack payments
gem "httparty"

# Phone number validation
gem "phonelib"

# Pagination
gem "kaminari"

# Background jobs
gem "sidekiq", "~> 7.0"

# Environment variables
gem "dotenv-rails", groups: [:development, :test]

# Image uploads (for profile photos on digital card)
gem "active_storage_validations"

gem "tzinfo-data", platforms: [:windows, :jruby]

group :development, :test do
  gem "debug"
  gem "rspec-rails"
  gem "factory_bot_rails"
  gem "faker"
end

group :development do
  gem "rubocop-rails", require: false
end