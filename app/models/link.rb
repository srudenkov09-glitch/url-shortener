class Link < ApplicationRecord
  URL_REGEX = %r{\Ahttps?://[^\s/$.?#].[^\s]*\z}i

  belongs_to :user, optional: true
  has_many :clicks, dependent: :destroy

  validates :original_url, presence: true, format: { with: URL_REGEX, message: "is not a valid URL" }
  validates :short_code, presence: true, uniqueness: true

  scope :active, -> { where("expires_at IS NULL OR expires_at > ?", Time.current) }

  def expired?
    expires_at.present? && expires_at <= Time.current
  end
end
