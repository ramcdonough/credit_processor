module Webhooks
  class TransactionsController < ApplicationController
    def create
      payload = JSON.parse(request.body.read)
      
      transaction_id = payload["id"]
      card_id = payload["card id"]
      amount_cents = payload["amount"]
      currency = payload["currency"]
      merchant_data = payload["merchant data"] || {}
      
      # Idempotency check
      if existing_transaction = Transaction.find_by(external_id: transaction_id)
        return render json: { approved: existing_transaction.status == 'approved' }
      end

      card = Card.find_by(external_id: card_id)
      
      unless card
        return render json: { approved: false }
      end

      is_approved = process_transaction(card, amount_cents, transaction_id, currency, merchant_data)
      
      render json: { approved: is_approved }
    rescue JSON::ParserError
      render json: { approved: false }, status: :bad_request
    rescue StandardError => e
      # In a real app, log this error
      Rails.logger.error("Transaction processing error: #{e.message}")
      render json: { approved: false }
    end

    private

    def process_transaction(card, amount, tx_id, currency, merchant_data)
      Account.transaction do
        account = card.account
        account.lock! # Prevent race conditions
        
        approved = true
        denial_reason = nil
        
        # Check 1: Card status
        if !card.active?
          approved = false
          denial_reason = "card_inactive"
        end
        
        # Check 2: Sufficient credit
        if approved && (account.available_credit_cents < amount)
          approved = false
          denial_reason = "insufficient_funds"
        end
        
        status = approved ? 'approved' : 'declined'
        
        Transaction.create!(
          card: card,
          external_id: tx_id,
          amount_cents: amount,
          currency: currency,
          merchant_category_code: merchant_data["category"],
          merchant_address: merchant_data["address"],
          status: status,
          denial_reason: denial_reason
        )
        
        if approved
          account.current_balance_cents += amount
          account.save!
        end
        
        approved
      end
    end
  end
end
