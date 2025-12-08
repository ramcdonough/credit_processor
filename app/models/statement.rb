class Statement < ApplicationRecord
  belongs_to :account
  
  validates :start_date, :end_date, :starting_balance_cents, :ending_balance_cents, presence: true
  
  scope :paid, -> { where(status: 'paid') }
  scope :outstanding, -> { where.not(status: 'paid') }
end
