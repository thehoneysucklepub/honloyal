class OtpMailer < ApplicationMailer
  def send_otp(user_email, otp_code, otp_type)
    @otp_code = otp_code
    @otp_type = otp_type
    @expires_in = 10

    subject = case otp_type.to_s
              when 'phone_verification', 'email_verification'
                'Verify your Honeysuckle account'
              when 'login'
                'Your Honeysuckle login code'
              else
                'Your Honeysuckle OTP code'
              end

    mail(to: user_email, subject: subject)
  end
end