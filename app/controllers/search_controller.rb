class SearchController < ApplicationController
  before_action :authenticate_user!

  def index
    @query = params[:q]

    if @query.present?
      # ユーザー検索（名前カラムがある場合は名前とメール、ない場合はメールから検索）
      if User.column_names.include?("name")
        @users = User.where("name LIKE ? OR email LIKE ?", "%#{@query}%", "%#{@query}%")
      else
        @users = User.where("email LIKE ?", "%#{@query}%")
      end

      # プロジェクト（Goal）検索：他人の非公開アカウントのプロジェクトは除外
      visible_user_ids = User.public_accounts.pluck(:id) + [current_user.id]
      @goals = Goal.where(user_id: visible_user_ids).where("title LIKE ?", "%#{@query}%")
    else
      @users = User.none
      @goals = Goal.none
    end
  end
end