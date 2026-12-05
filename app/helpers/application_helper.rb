module ApplicationHelper
  AVATAR_PALETTE = ["#5B87B5", "#479A92", "#659B6E", "#D4A13B", "#DC7F57", "#C96E82", "#8473B8", "#8C766A"].freeze

  def display_name_for(user)
    return "ゲスト" if user.nil?
    user.try(:name).presence || user.email.to_s.split("@").first
  end

  def avatar_color_for(user)
    return AVATAR_PALETTE.first if user&.id.nil?
    AVATAR_PALETTE[user.id % AVATAR_PALETTE.size]
  end
end
