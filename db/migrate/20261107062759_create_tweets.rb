class CreateTweets < ActiveRecord::Migration[8.1]
  def change
    create_table :tweets do |t|
      t.string :goal
      t.string :todo
      t.integer :time
      t.date :date
      t.text :body

      t.timestamps
    end
  end
end
