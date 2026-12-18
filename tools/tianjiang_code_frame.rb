# =====================================================================
# ★ TJ_CodeFrame — 物品/装备界面边框与说明文字（代码画线版）
# ---------------------------------------------------------------------
# 背景图 wupin.png 是整屏图，会被 mkxp_compat / TJUIAlign 横向拉伸；
# 图里烘焙的边框/分隔线位置和窗口文字坐标系各算各的，容易错位
# （例如装备说明第一行压到说明栏上边线）。
#
# 本脚本改用 Bitmap#fill_rect 按画布像素直接画同风格边框：
#   · 外框：深棕描边 + 米白高光 + 砖红带 + 深棕内线
#   · 底部说明栏：上边线 y=381..385、下边线 y=470..473、竖分隔 x≈99*F
#   · 文字按同一组坐标排版：首行顶 y=390（窗口 y=354 + 16 内缩 + 本地 20），
#     3 行正文 + 页脚完全落在上下边线之间（≤467），不再压线。
# 只替换 RPG::Cache.picture('wupin') 的引用（Scene_Item / Scene_Item2 /
# 战斗物品相关 5 处），其它图片素材不改。
# =====================================================================

module TianJiangCodeFrame
  FILL    = [167, 122, 185]   # 主填充（原图紫底）
  DARK    = [46, 6, 2]        # 深棕描边
  CREAM   = [243, 214, 196]   # 米白高光
  BRICK   = [180, 90, 62]     # 砖红带
  REDLINE = [150, 44, 26]     # 亮红过渡线

  PANEL_TOP    = 381          # 说明栏上边线（深色线顶行）
  PANEL_BOTTOM = 470          # 说明栏下边线（深色线顶行）
  LINE_H       = 4
  DIVIDER_X640 = 99           # 640 设计宽下竖分隔线中心

  def self.rect(bmp, x, y, w, h, rgb)
    return if w <= 0 || h <= 0
    bmp.fill_rect(x, y, w, h, Color.new(rgb[0], rgb[1], rgb[2], 255))
  end

  def self.frame(bmp, x, y, w, h, t, rgb)
    rect(bmp, x, y, w, t, rgb)
    rect(bmp, x, y + h - t, w, t, rgb)
    rect(bmp, x, y, t, h, rgb)
    rect(bmp, x + w - t, y, t, h, rgb)
  end

  def self.wupin_bitmap
    w = Graphics.width.to_i
    h = Graphics.height.to_i
    bmp = Bitmap.new(w, h)
    rect(bmp, 0, 0, w, h, FILL)

    # 外框（与 wupin.png 同风格的代码描边；不随整屏图拉伸）
    frame(bmp, 0, 0, w, h, 2, DARK)
    frame(bmp, 2, 2, w - 4, h - 4, 2, CREAM)
    frame(bmp, 4, 4, w - 8, h - 8, 5, BRICK)
    frame(bmp, 9, 9, w - 18, h - 18, 2, DARK)

    inset = 11
    # 底部说明栏上边线
    rect(bmp, inset, PANEL_TOP - 1, w - inset * 2, 1, CREAM)
    rect(bmp, inset, PANEL_TOP,     w - inset * 2, LINE_H, DARK)
    rect(bmp, inset, PANEL_TOP + LINE_H, w - inset * 2, 1, REDLINE)
    # 底部说明栏下边线
    rect(bmp, inset, PANEL_BOTTOM - 1, w - inset * 2, 1, REDLINE)
    rect(bmp, inset, PANEL_BOTTOM,     w - inset * 2, LINE_H, DARK)

    # 左侧物品图标格与右侧说明的竖分隔线（对齐 Scene_Item2 icon x=12 区）
    fx = (DIVIDER_X640 * w.to_f / 640.0).round
    fx = 100 if fx < 100
    top = PANEL_TOP
    vh = PANEL_BOTTOM + LINE_H - top
    rect(bmp, fx - 2, top, 1, vh, BRICK)
    rect(bmp, fx - 1, top, 3, vh, DARK)
    rect(bmp, fx + 2, top, 1, vh, CREAM)
    bmp
  end

  # 说明文字与边框共用的列线：640 设计坐标下从 x=100 开始，右边留 12px
  def self.text_left640
    100
  end

  def self.panel_font_desc
    18
  end

  def self.panel_line_h
    20
  end

  def self.panel_font_foot
    13
  end

  def self.panel_foot_h
    15
  end
end

class Window_Help_Self
  alias tj_codeframe_draw_tj_help draw_tj_help

  def draw_tj_help(description, footer)
    description = description.to_s
    key = [description, footer]
    return if @tj_help_render_key == key && self.contents
    @tj_help_render_key = key
    # 窗口 y=354（Scene_Item/Item2/战斗物品）；+16 内容内缩 +20 本地起点 = 390
    # 正文最多 3 行 * 20 + 2 + 页脚 15 = 97 <= 100，最低 y=467 < 下边线 470
    self.height = 132
    self.contents.dispose if self.contents
    self.contents = Bitmap.new(self.width - 32, 100)
    self.contents.font.name = ["Noto Sans CJK SC"]
    self.contents.font.color = normal_color

    avail = tj_codeframe_text_width
    self.contents.font.size = TianJiangCodeFrame.panel_font_desc
    lines = tj_codeframe_wrap(description, avail).first(3)
    base_y = 20
    lh = TianJiangCodeFrame.panel_line_h
    lines.each_with_index do |line, i|
      self.contents.draw_text(100, base_y + i * lh, 560, lh, line, 0)
    end

    foot_lines = tj_codeframe_wrap(footer, avail)
    foot_lines = foot_lines.first(lines.size >= 3 ? 1 : 2)
    self.contents.font.size = TianJiangCodeFrame.panel_font_foot
    fy = base_y + lines.size * lh + 2
    fh = TianJiangCodeFrame.panel_foot_h
    foot_lines.each_with_index do |line, i|
      self.contents.draw_text(100, fy + i * fh, 560, fh, line, 0)
    end
    self.visible = true
  end

  # 按当前 contents 实际宽度算可用文字像素（TJUIAlign 下 draw_text 的 x 会被缩放）
  def tj_codeframe_text_width
    w = self.contents.width.to_i
    if @tj_align && defined?(TJUIAlign) && TJUIAlign::F != 1.0
      x_actual = (100 * TJUIAlign::F + 16 * (TJUIAlign::F - 1.0)).round
      [w - x_actual - 12, 160].max
    else
      [w - 100 - 12, 160].max
    end
  end

  def tj_codeframe_wrap(text, width)
    lines = []
    line = ""
    text.to_s.each_char do |ch|
      if ch == "\n"
        lines << line
        line = ""
      elsif self.contents.text_size(line + ch).width <= width
        line += ch
      else
        lines << line unless line.empty?
        line = ch
      end
    end
    lines << line unless line.empty?
    lines
  end
end
