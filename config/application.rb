require_relative "boot"

require "rails/all"

Bundler.require(*Rails.groups)

module HoneysuckleApi
  class Application < Rails::Application
    config.load_defaults 7.2

    config.autoload_lib(ignore: %w[assets tasks])

    config.api_only = true

    # Fix for Windows: force Zeitwerk to eager-load all models at boot
    # so constants like OtpCode are always available without explicit require
    config.eager_load_paths << Rails.root.join("app/models")
  end
end