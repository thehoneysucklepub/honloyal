class ApplicationMailer < ActionMailer::Base
  default from: ENV.fetch('SMTP_FROM', 'info@honeysucklepub.com')
  layout 'mailer'
end