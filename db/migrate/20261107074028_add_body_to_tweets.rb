class AddBodyToTweets < ActiveRecord::Migration[8.1]
  def change
    add_column :tweets, :body, :text
  end
end
