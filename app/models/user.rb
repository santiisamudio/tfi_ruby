class User < ApplicationRecord
  has_secure_password
  has_many :sessions, dependent: :destroy
  has_many :catalog_syncs, dependent: :restrict_with_error

  normalizes :email_address, with: ->(e) { e.strip.downcase }

  ROLES = %w[admin editor].freeze

  validates :email_address, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :role, inclusion: { in: ROLES }
  validate :keeps_an_active_admin, on: :update

  def admin?
    role == "admin"
  end

  def editor?
    role == "editor"
  end

  private
    def keeps_an_active_admin
      was_active_admin = role_was == "admin" && active_was
      if was_active_admin && !(admin? && active?)
        other_admins = User.where(role: "admin", active: true).where.not(id: id)
        unless other_admins.exists?
          errors.add(:base, :last_admin)
        end
      end
    end
end
