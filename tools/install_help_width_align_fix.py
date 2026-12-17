# -*- coding: utf-8 -*-
"""修复仙术界面说明文字不随宽屏分辨率对齐的问题（三分支通用纯函数）。

问题：
  Window_Helpjineng 原初始化宽度 510；TJUIAlign 的 Window_Base#initialize
  钩子在 Scene_Skill 下把宽度按 F=canvas_w/640 放大、并记下 @tj_real_w=680。
  随后 TianJiangSkillLayout 才把宽度改成 464，但没同步 @tj_authored_w /
  @tj_real_w；Scene_Skill 再设 x=160 时，x= 钩子用旧的 680 算右边界
  160*F+680 > Graphics.width，于是把窗口钳回 x=173（应为 213），
  说明文字整体左移到左侧头像栏里。

修法：
  在 TianJiangSkillLayout 的 Window_Helpjineng#initialize 里，缩放对齐状态下
  直接把设计宽度定为 464，并同步 @tj_authored_w / @tj_real_w 与真实 window 宽。
  这样 x=160 → 213*1.333=213，右边界 213+619=832 ≤ 853，不再被钳回；
  说明文字随背景分隔线右移，且换行宽度按缩放后的 contents 宽度（568）计算。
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
    self.width = 464
    self.contents.dispose if self.contents != nil
    self.contents = Bitmap.new(self.width - 32, self.height - 32)
  end
end"""

NEW_INIT = """class Window_Helpjineng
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


def patch_code(code: bytes) -> bytes:
    s = code.decode("utf-8")
    crlf = "\r\n" in s
    s = s.replace("\r\n", "\n")
    if "class Window_Helpjineng" not in s or "tj_help_width_initialize" not in s:
        return code
    assert OLD_INIT in s, "Window_Helpjineng 初始化原文不匹配"
    s = s.replace(OLD_INIT, NEW_INIT, 1)
    if crlf:
        s = s.replace("\n", "\r\n")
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
    assert "@tj_real_w = (464 * TJUIAlign::F).round" in joined
    assert "@tj_authored_w = 464" in joined
    return out


def main():
    targets = sys.argv[1:] or [str(Path(__file__).resolve().parents[1] / "tianjiang_game" / "Data" / "Scripts.rxdata")]
    for t in targets:
        p = Path(t)
        raw = p.read_bytes()
        p.write_bytes(patch_scripts(raw))
        print("patched", p, len(raw), "->", p.stat().st_size)


if __name__ == "__main__":
    main()
