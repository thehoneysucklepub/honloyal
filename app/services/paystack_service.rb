class PaystackService
  BASE_URL = "https://api.paystack.co"
  SECRET_KEY = ENV.fetch("PAYSTACK_SECRET_KEY") { raise "PAYSTACK_SECRET_KEY not set!" }

  def self.initialize_transaction(email:, amount:, metadata: {})
    response = HTTParty.post(
      "#{BASE_URL}/transaction/initialize",
      headers: headers,
      body: {
        email:    email,
        amount:   amount,
        currency: "GHS",
        metadata: metadata
      }.to_json
    )
    JSON.parse(response.body, symbolize_names: true)
  rescue StandardError => e
    Rails.logger.error "Paystack initialize error: #{e.message}"
    { status: false, message: e.message }
  end

  def self.verify_transaction(reference)
    response = HTTParty.get(
      "#{BASE_URL}/transaction/verify/#{reference}",
      headers: headers
    )
    JSON.parse(response.body, symbolize_names: true)
  rescue StandardError => e
    Rails.logger.error "Paystack verify error: #{e.message}"
    { status: false, message: e.message }
  end

  def self.verify_webhook(payload, signature)
    expected = OpenSSL::HMAC.hexdigest(
      OpenSSL::Digest.new("sha512"),
      SECRET_KEY,
      payload
    )
    ActiveSupport::SecurityUtils.secure_compare(expected, signature.to_s)
  end

  private

  def self.headers
    {
      "Authorization" => "Bearer #{SECRET_KEY}",
      "Content-Type"  => "application/json"
    }
  end
end