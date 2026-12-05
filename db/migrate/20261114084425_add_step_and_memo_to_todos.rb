class AddStepAndMemoToTodos < ActiveRecord::Migration[8.1]
  def change
    add_column :todos, :step, :integer, default: 1, null: false
    add_column :todos, :memo, :text
  end
end