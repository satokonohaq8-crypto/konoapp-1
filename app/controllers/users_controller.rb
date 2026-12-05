class UsersController < ApplicationController
  before_action :authenticate_user!

  def show
    @user = User.find(params[:id])
    @goals = @user.goals

    # 該当ユーザーの全小目標と実績ログを取得してカレンダー用に統合
    all_todos = Todo.where(goal_id: @goals.pluck(:id)).ordered
    all_tweets = Tweet.includes(:goal, :likes).where(goal_id: @goals.pluck(:id))
    @events = all_todos.to_a + all_tweets.to_a

    # マイページ用の「今日やるべきこと」（未完了ゴール配下から抽出）
    active_goal_ids = @goals.where(completed: [false, nil]).pluck(:id)
    @today_todos = all_todos.select { |todo| active_goal_ids.include?(todo.goal_id) && todo.for_today? }

    # タイムライン表示用の実績ログ（新しい順）
    @tweets = all_tweets.order(created_at: :desc)
  end

  def following
    @user = User.find(params[:id])
    if @user != current_user && @user.private_account?
      redirect_to user_path(@user), alert: "このアカウントは非公開に設定されています。"
      return
    end
    @users = @user.following
    @active_tab = :following
    render :follow_list
  end

  def followers
    @user = User.find(params[:id])
    if @user != current_user && @user.private_account?
      redirect_to user_path(@user), alert: "このアカウントは非公開に設定されています。"
      return
    end
    @users = @user.followers
    @active_tab = :followers
    render :follow_list
  end
end