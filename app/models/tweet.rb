class Tweet < ApplicationRecord
  belongs_to :user
  belongs_to :goal
  has_many :likes, dependent: :destroy

  validates :body, presence: true

  # 指定したユーザーがすでに応援（いいね）しているか判定
  def liked_by?(user)
    return false if user.nil?

    likes.exists?(user_id: user.id)
  end

  # simple_calendar 表示用の日付定義（投稿日）
  def start_time
    created_at&.to_date
  end
end