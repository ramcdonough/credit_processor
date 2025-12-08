class Transaction < ApplicationRecord
  belongs_to :card
  
  validates :external_id, presence: true, uniqueness: true
  validates :amount_cents, presence: true, numericality: { greater_than: 0 }
  validates :status, presence: true, inclusion: { in: %w[approved declined] }
  
  # Validate that denial_reason is present if status is declined
  validates :denial_reason, presence: true, if: -> { status == 'declined' }
  
  # Serialize merchant_address if needed, but Rails 8 with SQLite/JSON might handle it automatically or via serialize
  # If the column type is :json, Rails handles it. 
  # However, to be safe and explicit:
  # serialize :merchant_address, coder: JSON
end
