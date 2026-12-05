class AddPositionToTodos < ActiveRecord::Migration[8.0]
  def up
    add_column :todos, :position, :integer

    # 既存のTodoに、ゴール・ステップごとの現在順で初期値を振る
    Todo.reset_column_information
    Todo.order(:goal_id, :step, :id).group_by { |t| [t.goal_id, t.step] }.each_value do |group|
      group.each_with_index do |todo, index|
        todo.update_column(:position, index + 1)
      end
    end
  end

  def down
    remove_column :todos, :position
  end
end