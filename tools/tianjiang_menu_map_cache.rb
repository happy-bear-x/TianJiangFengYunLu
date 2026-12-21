# =====================================================================
# ★ TJ_MenuMapCache — 菜单复用地图 Spriteset，避免反复重解码 HD 图块
# ---------------------------------------------------------------------
# 问题：189_Window_Base_CDTM_ 给 Scene_Menu / Scene_End 套了
# XRXS_MP7_Module，打开菜单时会 new 一整个 Spriteset_Map 当菜单背后的
# 地图背景；退出 Scene_Map 与退出 Scene_Menu 时又会 dispose 图块位图。
# RPG::Cache 检测到 disposed? 后，下一次创建 Spriteset_Map 必须重新
# PNG 解码 Tilesets/TJFYL.png（2x AA RGBA 512×18200，约 9.8MB）。
# 实测 40fps 下一次解码 1.6s 以上：按下 B 后要等 2.3s 菜单才出现，
# 关菜单回地图又要再等一次；每次进/出物品、仙术等子界面也会重来。
#
# 修法：地图的 Spriteset_Map 在 Scene_Map ↔ Scene_Menu / Scene_End /
# 菜单子界面之间交接复用，不再销毁重建：
#   · Scene_Map 退出去菜单时，Spriteset_Map#dispose 只把自身交给缓存
#     并隐藏 3 个 viewport（防止在别的场景背后露出来），不释放位图；
#   · Scene_Menu / Scene_End 的 create_spriteset 优先取缓存；
#   · 关闭菜单回地图时 Spriteset_Map.new 取回同一个实例；
#   · 缓存带地图令牌（$game_map 对象、events/data 对象、玩家对象），
#     读档/切图/新游戏导致令牌不符时直接丢弃缓存并正常新建；
#   · 回到标题画面时清空缓存，避免把上一局的 Spriteset 带到新游戏。
#
# 附带收益：打开/关闭菜单不再重新随机生成可见敌人（VisibleEnemyManager
# 的 setup 只在真正进入地图/换图时执行一次）。
# 注入位置：Main 之前（必须在 189 / 028 等原脚本之后）。
# =====================================================================

module TJMenuMapCache
  class << self
    def token
      return nil if $game_map.nil? || $game_player.nil?
      [$game_map.object_id, $game_map.map_id,
       $game_map.events.object_id, $game_map.data.object_id,
       $game_player.object_id]
    rescue Exception
      nil
    end

    def put(sp)
      return if sp.nil?
      if !@cached.nil? && @cached != sp
        dispose_raw(@cached)
      end
      @cached = sp
      @token = token
      hide(sp)
    rescue Exception
      nil
    end

    def take
      sp = @cached
      tok = @token
      @cached = nil
      @token = nil
      return nil if sp.nil?
      if !tok.nil? && tok == token && alive?(sp)
        show(sp)
        sp
      else
        dispose_raw(sp)
        nil
      end
    rescue Exception
      @cached = nil
      @token = nil
      nil
    end

    def clear
      sp = @cached
      @cached = nil
      @token = nil
      dispose_raw(sp) if sp
    rescue Exception
      nil
    end

    private

    def alive?(sp)
      sp.respond_to?(:tj_menu_cache_alive?) ? sp.tj_menu_cache_alive? : false
    end

    def hide(sp)
      sp.tj_menu_cache_hide if sp.respond_to?(:tj_menu_cache_hide)
    end

    def show(sp)
      sp.tj_menu_cache_show if sp.respond_to?(:tj_menu_cache_show)
    end

    def dispose_raw(sp)
      sp.tj_menu_cache_raw_dispose if sp && sp.respond_to?(:tj_menu_cache_raw_dispose)
    end
  end
end

class Spriteset_Map
  alias_method :tj_menu_cache_initialize, :initialize
  def initialize(*args)
    tj_menu_cache_initialize(*args)
    @tj_menu_cache_alive = true
  end

  def tj_menu_cache_alive?
    @tj_menu_cache_alive == true
  end

  def tj_menu_cache_hide
    @viewport1.visible = false if @viewport1
    @viewport2.visible = false if @viewport2
    @viewport3.visible = false if @viewport3
  end

  def tj_menu_cache_show
    @viewport1.visible = true if @viewport1
    @viewport2.visible = true if @viewport2
    @viewport3.visible = true if @viewport3
  end

  alias_method :tj_menu_cache_dispose_orig, :dispose
  def tj_menu_cache_raw_dispose
    return unless @tj_menu_cache_alive
    @tj_menu_cache_alive = false
    tj_menu_cache_dispose_orig
  end

  def dispose
    if @tj_menu_cache_alive &&
       defined?(Scene_Menu) && $scene.is_a?(Scene_Menu)
      TJMenuMapCache.put(self)
      return
    end
    tj_menu_cache_raw_dispose
  end

  class << self
    alias_method :tj_menu_cache_new_orig, :new
    def new(*args)
      if args.empty?
        cached = TJMenuMapCache.take
        return cached if cached
      end
      tj_menu_cache_new_orig(*args)
    end
  end
end

# 189_Window_Base_CDTM_ 通过 XRXS_MP7_Module 给这两个场景加了
# create_spriteset / dispose_spriteset；类自身的方法优先于 include 的模块。
class Scene_Menu
  def create_spriteset
    @spriteset = TJMenuMapCache.take || Spriteset_Map.new
  end

  def dispose_spriteset
    if @spriteset
      TJMenuMapCache.put(@spriteset)
      @spriteset = nil
    end
  end
end

class Scene_End
  def create_spriteset
    @spriteset = TJMenuMapCache.take || Spriteset_Map.new
  end

  def dispose_spriteset
    if @spriteset
      TJMenuMapCache.put(@spriteset)
      @spriteset = nil
    end
  end
end

# 回到标题（含退出游戏后重新开新档）时丢弃缓存，防止复用旧地图精灵集。
class Scene_Title
  alias_method :tj_menu_cache_title_main, :main
  def main
    TJMenuMapCache.clear
    tj_menu_cache_title_main
  end
end
