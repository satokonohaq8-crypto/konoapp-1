class AddPriorityToTodos < ActiveRecord::Migration[8.1]
  def change
    add_column :todos, :priority, :integer, default: 3, null: false
    add_column :todos, :priority_icon, :string, default: "⭐", null: false
  end
end
