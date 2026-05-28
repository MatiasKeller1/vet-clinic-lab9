class Vet < ApplicationRecord
  belongs_to :user, optional: true
  has_many :appointments, dependent: :destroy

  before_validation :normalize_email
  validates :first_name,     presence: true
  validates :last_name,      presence: true
  validates :specialization, presence: true
  validates :email,
            presence: true,
            uniqueness: { case_sensitive: false },
            format: { with: URI::MailTo::EMAIL_REGEXP }

  scope :by_specialization, ->(specialization) { where(specialization: specialization) }

  private
  def normalize_email
    self.email = email.to_s.strip.downcase if email.present?
  end
end