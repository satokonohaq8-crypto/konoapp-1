class RemoveNoteFromTweets < ActiveRecord::Migration[8.1]
  def change
    remove_column :tweets, :note, :text
  end
end
