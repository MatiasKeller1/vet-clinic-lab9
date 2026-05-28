class Owner < ApplicationRecord
  belongs_to :user, optional: true
  has_many :pets, dependent: :destroy
  before_validation :normalize_email

  validates :first_name, presence: true
  validates :last_name,  presence: true
  validates :phone,      presence: true
  validates :email,
            presence: true,
            uniqueness: { case_sensitive: false },
            format: { with: URI::MailTo::EMAIL_REGEXP }

  private
  def normalize_email
    self.email = email.to_s.strip.downcase if email.present?
  end
end