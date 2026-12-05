class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :goals, dependent: :destroy
  has_many :tweets, through: :goals
  has_many :likes, dependent: :destroy

  # フォロー・フォロワー関係
  has_many :active_relationships, class_name: "Relationship",
                                  foreign_key: "follower_id",
                                  dependent: :destroy
  has_many :passive_relationships, class_name: "Relationship",
                                   foreign_key: "followed_id",
                                   dependent: :destroy
  has_many :following, through: :active_relationships, source: :followed
  has_many :followers, through: :passive_relationships, source: :follower

  # 公開アカウントのみ絞り込むスコープ
  scope :public_accounts, -> { where(is_private: [false, nil]) }

  def follow(other_user)
    following << other_user unless self == other_user
  end

  def unfollow(other_user)
    active_relationships.find_by(followed_id: other_user.id)&.destroy
  end

  def following?(other_user)
    following.include?(other_user)
  end

  # 自分が獲得した応援（いいね）の合計数
  def total_likes_received
    Like.joins(tweet: :goal).where(goals: { user_id: id }).count
  end

  # 非公開アカウントかどうか
  def private_account?
    is_private == true
  end
end