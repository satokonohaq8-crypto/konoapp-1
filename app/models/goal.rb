class Goal < ApplicationRecord
  belongs_to :user
  has_many :todos, dependent: :destroy
  has_many :tweets, dependent: :destroy

  validates :title, presence: true

  # タイトルが空欄の小目標はスキップして保存する設定
  accepts_nested_attributes_for :todos,
    reject_if: proc { |attributes| attributes["title"].blank? },
    allow_destroy: true
  accepts_nested_attributes_for :tweets, reject_if: :all_blank, allow_destroy: true

  # デザインシステム：プロジェクト用テーマカラー（8色プリセット）
  # デザインシステム：プロジェクト用テーマカラー（識別性と柔らかさを両立した8色プリセット）
  THEME_COLORS = [
    { key: "airy_blue",     name: "エアリーブルー",     main: "#5B87B5", light: "#EDF4FB" },
    { key: "mint_teal",     name: "ミントティール",     main: "#479A92", light: "#EBF6F5" },
    { key: "sage_green",    name: "セージグリーン",     main: "#659B6E", light: "#EEF6EF" },
    { key: "mimosa_yellow", name: "ミモザイエロー",     main: "#D4A13B", light: "#FCF6E8" },
    { key: "apricot",       name: "アプリコット",       main: "#DC7F57", light: "#FDF0EA" },
    { key: "dusty_rose",    name: "ダスティローズ",     main: "#C96E82", light: "#FBEFF2" },
    { key: "lilac_purple",  name: "ライラックパープル", main: "#8473B8", light: "#F2EFFA" },
    { key: "cocoa_brown",   name: "ココアブラウン",     main: "#8C766A", light: "#F5F2F0" }
  ].freeze

  # 保存されている color（HEXコード）に対応するテーマ情報を返す（旧カラー互換付き）
  def theme_palette
    normalized = color.to_s.upcase.strip

    legacy_map = {
      "#6C8EB2" => "#5B87B5",
      "#4F46E5" => "#5B87B5",
      "#5C96A3" => "#479A92",
      "#06B6D4" => "#479A92",
      "#6FA38D" => "#659B6E",
      "#849E63" => "#659B6E",
      "#10B981" => "#659B6E",
      "#22C55E" => "#659B6E",
      "#CFA05B" => "#D4A13B",
      "#F59E0B" => "#D4A13B",
      "#D48A6A" => "#DC7F57",
      "#F97316" => "#DC7F57",
      "#CC858A" => "#C96E82",
      "#EC4899" => "#C96E82",
      "#8980B8" => "#8473B8",
      "#5C6BC0" => "#8473B8"
    }
    target_hex = legacy_map[normalized] || normalized

    THEME_COLORS.find { |c| c[:main].upcase == target_hex } || THEME_COLORS.first
  end

  # メイン色（丸ドット・進捗バー・文字色用）
  def main_color
    theme_palette[:main]
  end

  # 淡色（次にやる小目標ボックス・カレンダー予定枠背景用）
  def light_color
    theme_palette[:light]
  end

  # 完了した小目標の数を取得
  def completed_todos_count
    todos.select(&:completed?).size
  end

  # 小目標の達成率（%）を動的に計算
  def progress_percentage
    return 0 if todos.empty?

    ((completed_todos_count.to_f / todos.size) * 100).round
  end
end