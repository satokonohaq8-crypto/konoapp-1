class GoalsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_public_goal, only: [:show, :duplicate]
  before_action :set_goal, only: [:edit, :update, :destroy, :complete]

  def index
    @goals = current_user.goals

    # ユーザーが持っている全プロジェクトの小目標と実績ログを抽出してカレンダー用に統合
    all_todos = Todo.where(goal_id: @goals.pluck(:id))
    all_tweets = Tweet.where(goal_id: @goals.pluck(:id))
    @events = all_todos.to_a + all_tweets.to_a
  end

  def show
    @todos = @goal.todos
    @todo = Todo.new
    @tweets = @goal.tweets.order(created_at: :desc)
    @tweet = Tweet.new
    # 小目標と実績ログをカレンダー表示用に統合
    @events = @todos.to_a + @tweets.to_a
  end

  def new
    @goal = current_user.goals.build
    # 小目標の入力枠を3つ作成（Step 1〜3 を順番に初期セット）
    3.times do |i|
      @goal.todos.build(step: i + 1, priority: 3, priority_icon: "⭐", todo_type: 0)
    end
    # 実績ログの入力枠を1つ作成
    @goal.tweets.build
  end

  def create
    @goal = current_user.goals.build(goal_params)
    if @goal.save
      redirect_to goal_path(@goal), notice: "プロジェクトを作成しました！"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @goal.update(goal_params)
      redirect_to goal_path(@goal), notice: "プロジェクトを更新しました！"
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @goal.destroy
    redirect_to goals_path, notice: "プロジェクトを削除しました。", status: :see_other
  end

  def complete
    if @goal.completed?
      @goal.update!(completed: false, completed_at: nil)
      redirect_to goal_path(@goal), notice: "プロジェクトを進行中に戻しました。"
    else
      @goal.update!(completed: true, completed_at: Time.current)
      redirect_to goal_path(@goal), notice: "おめでとうございます！プロジェクトを完了しました！"
    end
  end

  def duplicate
    if @goal.user == current_user
      redirect_to goal_path(@goal), alert: "自分のプロジェクトはコピーできません。"
      return
    end

    new_goal = current_user.goals.build(
      title: @goal.title,
      color: @goal.color,
      deadline: nil,
      completed: false,
      completed_at: nil
    )

    @goal.todos.order(:id).each do |source_todo|
      new_goal.todos.build(
        title: source_todo.title,
        step: source_todo.step,
        memo: source_todo.memo,
        priority: source_todo.priority,
        priority_icon: source_todo.priority_icon,
        todo_type: source_todo.todo_type,
        target_count: source_todo.target_count,
        unit: source_todo.unit,
        current_count: 0,
        last_checked_on: nil,
        deadline: nil,
        completed: false
      )
    end

    if new_goal.save
      redirect_to goal_path(new_goal), notice: "「#{@goal.title}」のプランを自分の目標にコピーしました！"
    else
      redirect_to goal_path(@goal), alert: "プランのコピーに失敗しました。"
    end
  end

  private

  def set_public_goal
    @goal = Goal.find_by(id: params[:id])
    if @goal.nil?
      redirect_to root_path, alert: "対象の目標が見つかりません。"
      return
    end

    if @goal.user != current_user && @goal.user.private_account?
      redirect_to user_path(@goal.user), alert: "このアカウントは非公開に設定されています。"
      return
    end
  end

  def set_goal
    @goal = Goal.find_by(id: params[:id])

    if @goal.nil?
      redirect_to user_path(current_user), alert: "対象の目標が見つかりません。"
      return
    end

    # 自分以外のGoalならフォロー関係なく弾く
    if @goal.user != current_user
      redirect_to user_path(current_user), alert: "フォローしていない方は編集できません。"
      return
    end
  end

  def goal_params
    params.require(:goal).permit(
      :title,
      :deadline,
      :color,
      todos_attributes: [:id, :title, :deadline, :completed, :step, :memo, :priority, :priority_icon, :todo_type, :target_count, :unit, :_destroy],
      tweets_attributes: [:id, :body, :_destroy]
    )
  end
end