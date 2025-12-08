class CreateTransactions < ActiveRecord::Migration[8.0]
  def change
    create_table :transactions do |t|
      t.references :card, null: false, foreign_key: true
      t.string :external_id
      t.integer :amount_cents
      t.string :currency
      t.integer :merchant_category_code
      t.string :status
      t.string :merchant_name
      t.json :merchant_address

      t.timestamps
    end
  end
end
