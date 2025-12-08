class Account < ApplicationRecord
  has_many :cards
  has_many :transactions, through: :cards
  has_many :statements

  validates :credit_limit_cents, presence: true, numericality: { greater_than_or_equal_to: 0 }
  validates :current_balance_cents, presence: true, numericality: { greater_than_or_equal_to: 0 }

  def available_credit_cents
    credit_limit_cents - current_balance_cents
  end
end
