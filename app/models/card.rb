class Card < ApplicationRecord
  belongs_to :account
  has_many :transactions

  validates :external_id, presence: true, uniqueness: true
  validates :status, presence: true, inclusion: { in: %w[active inactive] }

  scope :active, -> { where(status: 'active') }

  def active?
    status == 'active'
  end
end
