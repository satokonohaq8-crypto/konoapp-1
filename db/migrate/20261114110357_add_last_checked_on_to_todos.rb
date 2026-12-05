class AddLastCheckedOnToTodos < ActiveRecord::Migration[8.1]
  def change
    add_column :todos, :last_checked_on, :date
  end
end
