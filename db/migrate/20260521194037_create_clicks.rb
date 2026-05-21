class CreateClicks < ActiveRecord::Migration[8.1]
  def change
    create_table :clicks do |t|
      t.references :link, foreign_key: true, null: false
      t.string :ip_address
      t.string :user_agent
      t.string :referer
      t.datetime :created_at, null: false
    end

    add_index :clicks, :created_at
  end
end
