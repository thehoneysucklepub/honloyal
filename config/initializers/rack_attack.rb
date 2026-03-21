class Rack::Attack
  # Throttle login attempts by IP
  throttle("login/ip", limit: 5, period: 1.minute) do |req|
    if req.path == "/api/v1/auth/login" && req.post?
      req.ip
    end
  end

  # Throttle login attempts by email
  throttle("login/email", limit: 5, period: 1.minute) do |req|
    if req.path == "/api/v1/auth/login" && req.post?
      req.params["email"]&.downcase
    end
  end

  # Throttle OTP requests by IP
  throttle("otp/ip", limit: 5, period: 5.minutes) do |req|
    if req.path.include?("/otp") && req.post?
      req.ip
    end
  end

  # Throttle OTP requests by phone
  throttle("otp/phone", limit: 3, period: 5.minutes) do |req|
    if req.path.include?("/otp") && req.post?
      req.params["phone"]
    end
  end

  # Throttle QR code generation
  throttle("qr/ip", limit: 30, period: 1.minute) do |req|
    if req.path.include?("/qr_code") && req.post?
      req.ip
    end
  end

  # Block suspicious requests
  blocklist("block bad actors") do |req|
    Rack::Attack::Allow2Ban.filter(req.ip, maxretry: 20, findtime: 1.minute, bantime: 1.hour) do
      req.path == "/api/v1/auth/login" && req.post?
    end
  end

  # Return JSON for throttled requests
  self.throttled_responder = lambda do |request|
    [
      429,
      { "Content-Type" => "application/json" },
      [{ error: "Too many requests. Please try again later." }.to_json]
    ]
  end
end