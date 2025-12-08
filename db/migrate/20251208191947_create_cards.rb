class CreateCards < ActiveRecord::Migration[8.0]
  def change
    create_table :cards do |t|
      t.references :account, null: false, foreign_key: true
      t.string :external_id
      t.string :status

      t.timestamps
    end
  end
end
