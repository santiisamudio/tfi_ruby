class AppSetting < ApplicationRecord
  validates :source_url, format: { with: %r{\Ahttps?://\S+\z}, message: "debe empezar con http:// o https://" }, allow_blank: true
end
