module GoalsHelper
  LEGACY_COLOR_PALETTE = {
    "#4f46e5" => { main: "#6C8EB2", light: "#EFF4FA" },
    "#5c6bc0" => { main: "#8980B8", light: "#F3F2FA" },
    "#10b981" => { main: "#6FA38D", light: "#EFF6F3" },
    "#22c55e" => { main: "#6FA38D", light: "#EFF6F3" },
    "#16a34a" => { main: "#849E63", light: "#F2F6EC" },
    "#06b6d4" => { main: "#5C96A3", light: "#EDF5F7" },
    "#f59e0b" => { main: "#CFA05B", light: "#FBF5EB" },
    "#f97316" => { main: "#D48A6A", light: "#FBF1EC" },
    "#ec4899" => { main: "#CC858A", light: "#FAF1F2" }
  }.freeze

  def resolve_goal_theme(raw_color)
    key = raw_color.to_s.downcase.strip
    if LEGACY_COLOR_PALETTE[key]
      LEGACY_COLOR_PALETTE[key]
    elsif key.present? && key.start_with?("#")
      { main: raw_color, light: "#{raw_color}14" }
    else
      { main: "#6C8EB2", light: "#EFF4FA" }
    end
  end
end
