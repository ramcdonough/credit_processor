class CreateAccounts < ActiveRecord::Migration[8.0]
  def change
    create_table :accounts do |t|
      t.string :name
      t.integer :credit_limit_cents
      t.integer :current_balance_cents

      t.timestamps
    end
  end
end
