class AddTrackingFieldsToTodos < ActiveRecord::Migration[7.1]
  def change
    add_column :todos, :todo_type, :integer, default: 0, null: false
    add_column :todos, :target_count, :integer
    add_column :todos, :current_count, :integer, default: 0, null: false
    add_column :todos, :unit, :string
  end
end