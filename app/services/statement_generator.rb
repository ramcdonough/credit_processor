class StatementGenerator
  def initialize(account)
    @account = account
  end

  def call
    last_statement = @account.statements.order(end_date: :desc).first
    
    start_date = if last_statement
                   last_statement.end_date + 1.day
                 else
                   @account.created_at.to_date
                 end
                 
    # Billing cycle logic (simple 30 days)
    end_date = start_date + 29.days
    
    # Do not generate partial statements for current period
    return nil if end_date >= Date.current
    
    starting_balance = last_statement ? last_statement.ending_balance_cents : 0
    
    # Find transactions in this window
    # Note: using created_at for simplicity. Posted_at is better.
    period_txs = @account.transactions.where(
      created_at: start_date.beginning_of_day..end_date.end_of_day,
      status: 'approved'
    )
    
    # Calculate balance changes
    # Assumption: All transactions in this table are charges (positive).
    # If we had payments, we would subtract.
    charges = period_txs.sum(:amount_cents)
    
    ending_balance = starting_balance + charges
    
    Statement.create!(
      account: @account,
      start_date: start_date,
      end_date: end_date,
      starting_balance_cents: starting_balance,
      ending_balance_cents: ending_balance,
      due_date: end_date + 25.days, # Typical grace period
      status: 'generated'
    )
  end
end

