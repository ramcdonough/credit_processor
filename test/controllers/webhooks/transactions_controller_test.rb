require "test_helper"

class Webhooks::TransactionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @active_card = cards(:active_card)
    @inactive_card = cards(:inactive_card)
    @poor_card = cards(:poor_card)
  end

  test "should approve valid transaction" do
    post webhooks_transactions_url, params: {
      "id" => "tx_1",
      "card id" => @active_card.external_id,
      "amount" => 5000,
      "currency" => "usd",
      "merchant data" => {
        "category" => 1234,
        "address" => {}
      }
    }.to_json, headers: { "Content-Type" => "application/json" }

    assert_response :success
    json = JSON.parse(response.body)
    assert json["approved"]
    
    assert_equal 5000, @active_card.account.reload.current_balance_cents
    assert Transaction.exists?(external_id: "tx_1", status: "approved", denial_reason: nil)
  end

  test "should decline inactive card" do
    post webhooks_transactions_url, params: {
      "id" => "tx_2",
      "card id" => @inactive_card.external_id,
      "amount" => 100,
      "currency" => "usd"
    }.to_json, headers: { "Content-Type" => "application/json" }

    assert_response :success
    json = JSON.parse(response.body)
    assert_not json["approved"]
    
    assert Transaction.exists?(external_id: "tx_2", status: "declined", denial_reason: "card_inactive")
  end

  test "should decline insufficient funds" do
    # Limit 1000, balance 900. Available 100. Request 200.
    post webhooks_transactions_url, params: {
      "id" => "tx_3",
      "card id" => @poor_card.external_id,
      "amount" => 200,
      "currency" => "usd"
    }.to_json, headers: { "Content-Type" => "application/json" }

    assert_response :success
    json = JSON.parse(response.body)
    assert_not json["approved"]
    
    assert Transaction.exists?(external_id: "tx_3", status: "declined", denial_reason: "insufficient_funds")
  end
  
  test "idempotency check" do
    # First request
    post webhooks_transactions_url, params: {
      "id" => "tx_idempotent",
      "card id" => @active_card.external_id,
      "amount" => 100,
      "currency" => "usd"
    }.to_json, headers: { "Content-Type" => "application/json" }
    
    assert_response :success
    assert JSON.parse(response.body)["approved"]
    
    # Second request with same ID
    post webhooks_transactions_url, params: {
      "id" => "tx_idempotent",
      "card id" => @active_card.external_id,
      "amount" => 100,
      "currency" => "usd"
    }.to_json, headers: { "Content-Type" => "application/json" }
    
    assert_response :success
    assert JSON.parse(response.body)["approved"]
    
    # Balance should only increase once (100)
    assert_equal 100, @active_card.account.reload.current_balance_cents
  end
end
