# -*- coding: utf-8 -*-
"""修复战斗中选择仙术时的说明文字不随宽屏分辨率对齐（三分支通用纯函数）。

问题：
  战斗（Scene_Battle 3新#start_skill_select）用 Window_Helpjineng 建
  @help3_window，随后设 x=160、y=320。战斗不在 TJUIAlign::SCENES 内，
  Window_Base#initialize 的 @tj_align 为 false；但战斗背景图 jineng 仍被
  mkxp_compat 按 F=canvas_w/640≈1.333 横向拉伸（分隔线在 213 处）。
  结果窗口停在 x=160（未缩放），说明文字偏左压进头像栏/分隔线左侧，
  与菜单里修过的仙术说明错位是同一类问题。

修法：
  Window_Helpjineng#initialize 在 Scene_Battle 下也按同样的缩放规则接管：
  设 @tj_align=true、设计宽 464、真实宽 (464*F).round=619，并用缩窄后的
  设计宽重建 contents（contents= 钩子按 F 加宽并打 @tj_f 标记）。
  随后场景里 x=160 被 x= 钩子映射为 213，右边界 213+619=832<=853 不会被
  钳回；文字起点与菜单仙术说明一致，落在背景分隔线右侧。
  菜单 Scene_Skill 路径行为不变；F==1.0（640 宽）时保持原样。
"""
import sys
import zlib
from pathlib import Path

from rubymarshal.reader import loads
from rubymarshal.writer import writes

OLD_INIT = """class Window_Helpjineng
  alias tj_help_width_initialize initialize

  def initialize
    tj_help_width_initialize
    if @tj_align && defined?(TJUIAlign) && TJUIAlign::F != 1.0
      @tj_authored_w = 464
      @tj_real_w = (464 * TJUIAlign::F).round
      self.width = @tj_real_w
    else
      self.width = 464
    end
    self.contents.dispose if self.contents != nil
    self.contents = Bitmap.new(self.width - 32, self.height - 32)
  end
end"""

NEW_INIT = """class Window_Helpjineng
  alias tj_help_width_initialize initialize

  def initialize
    tj_help_width_initialize
    # 战斗中的技能说明窗（help3_window）不走 TJUIAlign.active?（只列了菜单场景），
    # 但战斗背景图同样按 F 横向拉伸；这里按同样规则接管缩放与 x= 映射。
    battle = defined?(Scene_Battle) && $scene.is_a?(Scene_Battle)
    if (@tj_align || battle) && defined?(TJUIAlign) && TJUIAlign::F != 1.0
      @tj_align = true
      @tj_authored_w = 464
      @tj_real_w = (464 * TJUIAlign::F).round
      self.width = @tj_real_w
    else
      @tj_authored_w = 464
      @tj_real_w = 464
      self.width = 464
    end
    self.contents.dispose if self.contents != nil
    self.contents = Bitmap.new(self.width - 32, self.height - 32)
  end
end"""

# 首版补丁（已写进 Scripts.rxdata 时用于升级到补齐 else 分支的版本）
V1_INIT = """class Window_Helpjineng
  alias tj_help_width_initialize initialize

  def initialize
    tj_help_width_initialize
    # 战斗中的技能说明窗（help3_window）不走 TJUIAlign.active?（只列了菜单场景），
    # 但战斗背景图同样按 F 横向拉伸；这里按同样规则接管缩放与 x= 映射。
    battle = defined?(Scene_Battle) && $scene.is_a?(Scene_Battle)
    if (@tj_align || battle) && defined?(TJUIAlign) && TJUIAlign::F != 1.0
      @tj_align = true
      @tj_authored_w = 464
      @tj_real_w = (464 * TJUIAlign::F).round
      self.width = @tj_real_w
    else
      self.width = 464
    end
    self.contents.dispose if self.contents != nil
    self.contents = Bitmap.new(self.width - 32, self.height - 32)
  end
end"""


def patch_code(code: bytes) -> bytes:
    s = code.decode("utf-8")
    if "class Window_Helpjineng" not in s or "tj_help_width_initialize" not in s:
        return code
    if NEW_INIT in s:
        return code
    if V1_INIT in s:
        s = s.replace(V1_INIT, NEW_INIT, 1)
    else:
        assert OLD_INIT in s, "Window_Helpjineng 初始化原文不匹配"
        s = s.replace(OLD_INIT, NEW_INIT, 1)
    return s.encode("utf-8")


def _name(entry):
    n = entry[1]
    return n.decode("utf-8", "replace") if isinstance(n, bytes) else str(getattr(n, "text", n))


def patch_scripts(raw: bytes) -> bytes:
    data = loads(raw)
    hit = 0
    for e in data:
        code = zlib.decompress(e[2])
        new = patch_code(code)
        if new != code:
            e[2] = zlib.compress(new, 9)
            hit += 1
    assert hit == 1, "应只改到 1 个脚本，实际 %d" % hit
    out = writes(data)
    check = loads(out)
    joined = "\n".join(zlib.decompress(x[2]).decode("utf-8", "replace") for x in check)
    assert "battle = defined?(Scene_Battle) && $scene.is_a?(Scene_Battle)" in joined
    assert "@tj_real_w = (464 * TJUIAlign::F).round" in joined
    return out


def main():
    targets = sys.argv[1:] or [str(Path(__file__).resolve().parents[1] / "tianjiang_game" / "Data" / "Scripts.rxdata")]
    for t in targets:
        p = Path(t)
        raw = p.read_bytes()
        out = patch_scripts(raw)
        p.write_bytes(out)
        print("patched", p, len(raw), "->", len(out))


if __name__ == "__main__":
    main()
