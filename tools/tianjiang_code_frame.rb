# =====================================================================
# ★ TJ_CodeFrame — 菜单整屏背景改为代码画线（纯色填充 + 向量边框）
# ---------------------------------------------------------------------
# 背景图（wupin / wupinshiyong / chuandai / 更换栏 / 状态 / jineng /
# 买 / 卖 / 输入）都是整屏图，会被 mkxp_compat / TJUIAlign 横向拉伸；
# 图里烘焙的边框和分隔线位置跟窗口文字各算各的，容易错位（例如装备
# 说明第一行压到说明栏上边线）。
#
# 本脚本改用 Bitmap#fill_rect 按画布像素直接画同风格边框，坐标统一
# 以 640×480 设计坐标书写（x 按画布宽/640 映射，y 不变），文字窗口
# 的坐标映射与之一致，不会再出现「图里一条线、文字另一套坐标」。
#
#   · wupin       物品/装备主界面：外框 + 底部说明栏上下线 + 左列分隔
#   · wupinshiyong 使用/装备对象界面：棕色外底 + 面板 + 左列上下分隔
#   · chuandai    穿戴界面：米色外底 + 三个紫色面板 + 「说明」标签
#   · 更换栏       穿戴选装备界面：紫底 + 外框
#   · 状态         状态界面：蓝底格子 + 桃色纹块 + 外框
#   · jineng       技能界面：紫底 + 外框 + 中下分隔线
#   · 买 / 卖      商店界面：深紫底 + 外框 + 竖线/横线 + 圆形买/卖印
#   · 输入         购买数量弹窗（364×230，使用原 1x 尺寸）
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

  WUPIN_SHIYONG_OUTER = [188, 117, 92]
  CHUANDAI_OUTER      = [207, 190, 163]
  CHUANDAI_BRICK      = [231, 182, 164]
  STATE_OUTER         = [209, 192, 165]
  STATE_BLUE          = [136, 171, 218]
  STATE_PEACH         = [228, 172, 154]
  SHOP_FILL           = [117, 79, 157]
  SHOP_LIGHT          = [167, 122, 185]
  INPUT_DARK          = [105, 12, 4]
  INPUT_BTN           = [179, 72, 44]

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

  # -------------------------------------------------------------------
  # 设计坐标（640×480）绘图原语：p.call(x0, y0, x1, y1, rgb)
  # x0/x1 为设计像素边界（左闭右开），y 不做纵向缩放。
  # -------------------------------------------------------------------
  def self.sprite_proc(bmp)
    w = bmp.width
    lambda do |x0, y0, x1, y1, rgb|
      xa = (x0 * w / 640.0).round
      xb = (x1 * w / 640.0).round
      rect(bmp, xa, y0, xb - xa, y1 - y0, rgb) if xb > xa && y1 > y0
    end
  end

  # 战斗子界面（非 TJUIAlign 场景）：窗口按 640 居中、不缩放，
  # 背景几何也按 640 居中（宽画布两侧用外底色补满）。
  def self.center_proc(bmp)
    shift = (bmp.width - 640) / 2
    lambda do |x0, y0, x1, y1, rgb|
      rect(bmp, shift + x0, y0, x1 - x0, y1 - y0, rgb) if x1 > x0 && y1 > y0
    end
  end

  # TJUIAlign 窗口的 contents 位图：draw/fill 的 x 会被钩子乘 F 并补偿
  # 16*(F-1)，此处传 (设计 x - 16) 即可落到画布设计坐标 x*F 处。
  def self.contents_proc(bmp)
    lambda do |x0, y0, x1, y1, rgb|
      if x1 > x0 && y1 > y0
        bmp.fill_rect(x0 - 16, y0 - 16, x1 - x0, y1 - y0,
                      Color.new(rgb[0], rgb[1], rgb[2], 255))
      end
    end
  end

  def self.dframe(p, x0, y0, x1, y1, t, rgb)
    p.call(x0, y0, x1, y0 + t, rgb)
    p.call(x0, y1 - t, x1, y1, rgb)
    p.call(x0, y0, x0 + t, y1, rgb)
    p.call(x1 - t, y0, x1, y1, rgb)
  end

  # 统一的四层描边（与 wupin_bitmap 同风格，总厚 11 设计像素）
  def self.bevel_frame(p, x0, y0, x1, y1)
    dframe(p, x0, y0, x1, y1, 2, DARK)
    dframe(p, x0 + 2, y0 + 2, x1 - 2, y1 - 2, 2, CREAM)
    dframe(p, x0 + 4, y0 + 4, x1 - 4, y1 - 4, 5, BRICK)
    dframe(p, x0 + 9, y0 + 9, x1 - 9, y1 - 9, 2, DARK)
  end

  def self.line_h(p, x0, x1, y, t = 3)
    p.call(x0, y - 1, x1, y, CREAM)
    p.call(x0, y, x1, y + t, DARK)
    p.call(x0, y + t, x1, y + t + 1, BRICK)
  end

  def self.line_v(p, x, y0, y1, t = 3)
    p.call(x - 1, y0, x, y1, BRICK)
    p.call(x, y0, x + t, y1, DARK)
    p.call(x + t, y0, x + t + 1, y1, CREAM)
  end

  # -------------------------------------------------------------------
  # wupin：物品/装备主界面（成品保持不变）
  # -------------------------------------------------------------------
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

  # -------------------------------------------------------------------
  # wupinshiyong：使用/装备对象界面
  # -------------------------------------------------------------------
  def self.render_wupinshiyong(p)
    p.call(0, 0, 640, 480, WUPIN_SHIYONG_OUTER)
    p.call(0, 80, 640, 400, FILL)
    bevel_frame(p, 0, 80, 640, 400)
    # 左列横向分隔线（y≈252..255）
    p.call(12, 251, 158, 252, CREAM)
    p.call(12, 252, 158, 255, DARK)
    p.call(12, 255, 158, 256, BRICK)
    # 竖分隔线（x≈154..157，自面板内顶到底）
    p.call(153, 92, 154, 389, BRICK)
    p.call(154, 92, 157, 389, DARK)
    p.call(157, 92, 158, 389, CREAM)
  end

  def self.wupinshiyong_bitmap
    bmp = Bitmap.new(Graphics.width.to_i, Graphics.height.to_i)
    render_wupinshiyong(sprite_proc(bmp))
    bmp
  end

  # Window_zhuangbei#refresh 内用：把同款面板画进已缩放的 contents 位图，
  # 作为不透明底遮住下层窗口；边缘露出的部分由底层 @backuse 精灵补足。
  def self.paint_wupinshiyong_contents(contents)
    render_wupinshiyong(contents_proc(contents))
  end

  # -------------------------------------------------------------------
  # chuandai / 更换栏：穿戴界面
  # -------------------------------------------------------------------
  def self.render_chuandai(p)
    p.call(0, 0, 640, 480, CHUANDAI_OUTER)
    p.call(0, 80, 640, 400, CHUANDAI_BRICK)
    bevel_frame(p, 0, 80, 640, 400)
    [[19, 91, 192, 277], [224, 91, 616, 277], [19, 286, 616, 384]].each do |x0, y0, x1, y1|
      p.call(x0, y0, x1, y1, FILL)
      dframe(p, x0, y0, x1, y1, 3, DARK)
    end
  end

  def self.chuandai_bitmap
    bmp = Bitmap.new(Graphics.width.to_i, Graphics.height.to_i)
    render_chuandai(sprite_proc(bmp))
    begin
      bmp.font.name = ["Noto Sans CJK SC"]
      bmp.font.size = 24
      bmp.font.color = Color.new(55, 14, 24, 255)
      tx = lambda { |x| (x * bmp.width / 640.0).round }
      bmp.draw_text(tx.call(234), 96, tx.call(310) - tx.call(234), 36, "说明", 0)
    rescue Exception
    end
    bmp
  end

  def self.genghuanlan_bitmap
    bmp = Bitmap.new(Graphics.width.to_i, Graphics.height.to_i)
    p = sprite_proc(bmp)
    p.call(0, 0, 640, 480, FILL)
    bevel_frame(p, 0, 0, 640, 480)
    bmp
  end

  # -------------------------------------------------------------------
  # 状态：菜单（拉伸铺满）与战斗内（640 居中、不缩放）两版
  # -------------------------------------------------------------------
  def self.zbox(p, x0, y0, x1, y1, patches)
    p.call(x0, y0, x1, y1, STATE_BLUE)
    patches.each { |px0, py0, px1, py1| p.call(px0, py0, px1, py1, STATE_PEACH) }
    dframe(p, x0, y0, x1, y1, 4, DARK)
  end

  def self.render_zhuangtai(p)
    p.call(0, 0, 640, 480, STATE_OUTER)
    p.call(0, 80, 640, 400, STATE_PEACH)
    bevel_frame(p, 0, 80, 640, 400)

    # 左上 L 形格
    p.call(19, 91, 264, 152, STATE_BLUE)
    p.call(19, 152, 192, 277, STATE_BLUE)
    p.call(19, 91, 264, 95, DARK)
    p.call(260, 91, 264, 152, DARK)
    p.call(189, 148, 264, 152, DARK)
    p.call(189, 148, 193, 277, DARK)
    p.call(19, 273, 192, 277, DARK)
    p.call(19, 91, 23, 277, DARK)

    zbox(p, 288, 91, 616, 181, [[297, 100, 369, 172]])
    zbox(p, 224, 187, 376, 277, [[233, 196, 306, 268]])
    zbox(p, 387, 187, 616, 277, [[396, 196, 469, 268]])
    zbox(p, 19, 285, 213, 384, [[28, 294, 101, 375]])
    zbox(p, 224, 285, 376, 384, [[233, 294, 306, 375]])
    zbox(p, 387, 285, 616, 384, [[396, 294, 469, 375]])
  end

  def self.zhuangtai_bitmap
    bmp = Bitmap.new(Graphics.width.to_i, Graphics.height.to_i)
    render_zhuangtai(sprite_proc(bmp))
    bmp
  end

  def self.zhuangtai_center_bitmap
    bmp = Bitmap.new(Graphics.width.to_i, Graphics.height.to_i)
    rect(bmp, 0, 0, bmp.width, bmp.height, STATE_OUTER)
    render_zhuangtai(center_proc(bmp))
    bmp
  end

  # -------------------------------------------------------------------
  # jineng：技能界面
  # -------------------------------------------------------------------
  def self.render_jineng(p)
    p.call(0, 0, 640, 480, FILL)
    bevel_frame(p, 0, 0, 640, 480)
    line_h(p, 14, 626, 293, 3)
    line_v(p, 167, 293, 467, 3)
  end

  def self.jineng_bitmap
    bmp = Bitmap.new(Graphics.width.to_i, Graphics.height.to_i)
    render_jineng(sprite_proc(bmp))
    bmp
  end

  # -------------------------------------------------------------------
  # 买 / 卖：商店界面（同一套框，左上角圆形「买」「卖」印不同）
  # -------------------------------------------------------------------
  def self.shop_bitmap(label)
    bmp = Bitmap.new(Graphics.width.to_i, Graphics.height.to_i)
    p = sprite_proc(bmp)
    p.call(0, 0, 640, 480, SHOP_FILL)
    bevel_frame(p, 0, 0, 640, 480)

    line_v(p, 189, 25, 450, 3)
    line_h(p, 28, 190, 188, 4)
    line_h(p, 28, 190, 390, 4)

    # 左上角圆形标记：外圈深色 + 内圈浅紫 + 买/卖
    cx = 42
    cy = 45
    (-22..22).each do |dy|
      hw = Math.sqrt(22 * 22 - dy * dy)
      p.call(cx - hw, cy + dy, cx + hw + 1, cy + dy + 1, DARK)
    end
    (-19..19).each do |dy|
      hw = Math.sqrt(19 * 19 - dy * dy)
      p.call(cx - hw, cy + dy, cx + hw + 1, cy + dy + 1, SHOP_LIGHT)
    end
    begin
      tx = lambda { |x| (x * bmp.width / 640.0).round }
      bmp.font.name = ["Noto Sans CJK SC"]
      bmp.font.size = 26
      bmp.font.color = Color.new(70, 18, 30, 255)
      bmp.draw_text(tx.call(cx - 22), cy - 16, tx.call(cx + 23) - tx.call(cx - 22), 32, label, 1)
    rescue Exception
    end
    bmp
  end

  def self.mai_bitmap
    shop_bitmap("买")
  end

  def self.sell_bitmap
    shop_bitmap("卖")
  end

  # -------------------------------------------------------------------
  # 输入：购买数量弹窗底板（364×230，原 1x 尺寸，场景按 zoom_x=F 显示）
  # -------------------------------------------------------------------
  def self.shuru_bitmap
    w = 364
    h = 230
    bmp = Bitmap.new(w, h)
    p = lambda do |x0, y0, x1, y1, rgb|
      rect(bmp, x0, y0, x1 - x0, y1 - y0, rgb) if x1 > x0 && y1 > y0
    end

    # 内部底色：上紫、下桃；中部深色分隔线
    p.call(6, 2, 358, 124, FILL)
    p.call(6, 126, 358, 228, STATE_PEACH)
    p.call(6, 123, 358, 124, [233, 185, 167])
    p.call(6, 124, 358, 126, INPUT_DARK)

    # 数量输入框（紫色凹槽）
    p.call(172, 135, 259, 164, FILL)

    # 左右两个按钮：深色外框 + 砖红框 + 紫心 + 四角米白饰块
    [71, 219].each do |bx|
      p.call(bx, 172, bx + 84, 216, INPUT_DARK)
      p.call(bx + 1, 173, bx + 83, 215, INPUT_BTN)
      p.call(bx + 12, 183, bx + 72, 205, FILL)
      [[bx + 13, 174, bx + 20, 177], [bx + 64, 174, bx + 71, 177],
       [bx + 13, 211, bx + 20, 214], [bx + 64, 211, bx + 71, 214]].each do |cx0, cy0, cx1, cy1|
        p.call(cx0, cy0, cx1, cy1, CREAM)
      end
    end

    # 锯齿边框：左右厚 6、上下厚 2，周期约 20px 留 2px 缺口透出背景
    [0, 228].each do |by|
      p.call(0, by, 5, by + 2, INPUT_DARK)
      x = 7
      while x < w
        p.call(x, by, [x + 18, w].min, by + 2, INPUT_DARK)
        x += 20
      end
    end
    [0, 358].each do |bx|
      p.call(bx, 0, bx + 6, 14, INPUT_DARK)
      y = 16
      while y < h
        p.call(bx, y, bx + 6, [y + 18, h].min, INPUT_DARK)
        y += 20
      end
    end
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
