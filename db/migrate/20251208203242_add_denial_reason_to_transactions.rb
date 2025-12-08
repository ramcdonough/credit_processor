class AddDenialReasonToTransactions < ActiveRecord::Migration[8.0]
  def change
    add_column :transactions, :denial_reason, :string
  end
end
