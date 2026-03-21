Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins ENV.fetch("FRONTEND_URL", "http://localhost:3000, https://loyalty.honeysucklepub.com, https://www.loyalty.honeysucklepub.com"),
             ENV.fetch("ANGULAR_URL", "http://localhost:4200, https://accounts.honeysucklepub.com, https://www.accounts.honeysucklepub.com"),
             "http://localhost:3001, https://honeysucklepub.com, https://www.honeysucklepub.com"

    resource "*",
      headers: :any,
      methods: [:get, :post, :put, :patch, :delete, :options, :head],
      credentials: true,
      expose: ["Authorization"]
  end
end