module JwtConfig
  SECRET_KEY = ENV.fetch("JWT_SECRET_KEY") { raise "JWT_SECRET_KEY is not set!" }
  EXPIRY_HOURS = ENV.fetch("JWT_EXPIRY_HOURS", 24).to_i
  REFRESH_EXPIRY_DAYS = ENV.fetch("JWT_REFRESH_EXPIRY_DAYS", 30).to_i

  def self.encode(payload)
    payload[:exp] = EXPIRY_HOURS.hours.from_now.to_i
    JWT.encode(payload, SECRET_KEY, "HS256")
  end

  def self.decode(token)
    decoded = JWT.decode(token, SECRET_KEY, true, { algorithm: "HS256" })
    HashWithIndifferentAccess.new(decoded[0])
  rescue JWT::ExpiredSignature
    raise JWT::ExpiredSignature, "Token has expired"
  rescue JWT::DecodeError => e
    raise JWT::DecodeError, "Invalid token: #{e.message}"
  end
end