class CreateStatements < ActiveRecord::Migration[8.0]
  def change
    create_table :statements do |t|
      t.references :account, null: false, foreign_key: true
      t.date :start_date
      t.date :end_date
      t.integer :starting_balance_cents
      t.integer :ending_balance_cents
      t.date :due_date
      t.string :status

      t.timestamps
    end
  end
end
