class CreateLinks < ActiveRecord::Migration[8.1]
  def change
    create_table :links do |t|
      t.references :user, foreign_key: true, null: true
      t.string :original_url, null: false
      t.string :short_code, null: false
      t.datetime :expires_at
      t.integer :clicks_count, null: false, default: 0

      t.timestamps
    end

    add_index :links, :short_code, unique: true
    add_index :links, :expires_at
  end
end
