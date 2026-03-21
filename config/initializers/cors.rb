Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins "http://localhost:3000",
            "http://localhost:3001",
            "http://localhost:4200",
            "https://honeysucklepub.com",
            "https://www.honeysucklepub.com",
            "https://loyalty.honeysucklepub.com",
            "https://www.loyalty.honeysucklepub.com",
            "https://accounts.honeysucklepub.com",
            "https://www.accounts.honeysucklepub.com",
            ENV.fetch("FRONTEND_URL", ""),
            ENV.fetch("ANGULAR_URL", "")

    resource "*",
      headers: :any,
      methods: [:get, :post, :put, :patch, :delete, :options, :head],
      credentials: true,
      expose: ["Authorization"]
  end
end
