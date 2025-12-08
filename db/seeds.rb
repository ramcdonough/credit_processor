puts "Cleaning up database..."
# Order matters due to foreign key constraints if dependent: :restrict
# But usually rails configured with dependent: :destroy or cascade handles it.
# Safest to delete children first.
Transaction.destroy_all
Statement.destroy_all # Statements belong to Accounts
Card.destroy_all      # Cards belong to Accounts
Account.destroy_all

puts "Creating accounts..."
account = Account.create!(
  name: "Main Account",
  credit_limit_cents: 1000000, # $10,000.00
  current_balance_cents: 0
)

puts "Creating cards..."
active_card = Card.create!(
  account: account,
  external_id: "card_001",
  status: "active"
)

inactive_card = Card.create!(
  account: account,
  external_id: "card_002",
  status: "inactive"
)

puts "Creating transactions..."

def create_transaction(card, id, amount, approved, merchant, category)
  status = approved ? 'approved' : 'declined'
  
  Transaction.create!(
    card: card,
    external_id: id,
    amount_cents: amount,
    currency: "USD",
    merchant_category_code: category,
    status: status,
    merchant_name: merchant,
    merchant_address: {
      line_1: "123 Main St",
      line_2: "Unit 1",
      city: "San Francisco",
      state: "CA",
      country: "US"
    }
  )

  if approved
    account = card.account
    account.current_balance_cents += amount
    account.save!
  end
end

# Approved transactions on active card
create_transaction(active_card, "transaction_001", 2500, true, "Grocery Store", 5411)   # $25.00
create_transaction(active_card, "transaction_002", 1200, true, "Coffee Shop", 5812)     # $12.00
create_transaction(active_card, "transaction_003", 10000, true, "Online Retailer", 5311) # $100.00

# Declined transaction (over limit or other reason simulating logic)
# Note: In seeds we just set the status, we don't necessarily need to enforce the limit logic 
# unless we use the service, but here we are just creating data.
create_transaction(active_card, "transaction_004", 5000000, false, "Luxury Car Dealer", 5511) # $50,000.00

# Transaction on inactive card (should be declined in real life, let's make it declined here)
create_transaction(inactive_card, "transaction_005", 1500, false, "Lunch Place", 5812)

puts "Seeding complete!"
puts "Account Balance: #{account.reload.current_balance_cents} cents"
