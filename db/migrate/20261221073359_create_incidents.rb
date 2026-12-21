class CreateIncidents < ActiveRecord::Migration[8.0]
  def change
    create_table :incidents do |t|
      t.references :machine, null: false, foreign_key: true
      t.text :description
      t.string :severity
      t.string :category
      t.text :ai_summary
      t.text :suggested_action
      t.string :ai_status, default: "pending", null: false

      t.timestamps
    end
  end
end
