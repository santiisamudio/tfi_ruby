class AppSetting < ApplicationRecord
  validates :source_url, presence: true, format: { with: %r{\Ahttps?://\S+\z}, message: "debe empezar con http:// o https://", allow_blank: true }
end
