# -*- coding: utf-8 -*-
"""修复战斗中选中单体技能后技能窗仍显示、遮挡目标选择界面（三分支通用纯函数）。

根因：
  TianJiangSkillLayout 包装了 Scene_Battle#update_phase3_skill_select：
  先调用原方法，然后无条件执行 @skill_window.visible = true。
  但原方法（179_Scene_Battle_3新）在按下确定选中单体技能时，会先把
  @skill_window.visible 置为 false，再调用 start_enemy_select /
  start_actor_select 进入目标选择。
  包装方法随后又把 visible 改回 true，于是进入目标选择的那一帧技能窗
  被重新显示；下一帧按 @enemy_arrow / @actor_arrow 走目标选择分支，
  不再调用 update_phase3_skill_select，技能窗就一直盖在目标界面上。

修法：
  原方法每帧开头都会先把 @skill_window.visible 置 true，仅在“已选中
  单体技能、切入目标选择”的那一帧把它置 false（之后取消目标选择回来
  时原方法会重新置 true）。因此这里只在 @skill_window.visible 为 true
  时补 opacity，不再强制显示；status_window 的隐藏条件本来就带
  @skill_window.visible，无需改动。
"""
import sys
import zlib
from pathlib import Path

from rubymarshal.reader import loads
from rubymarshal.writer import writes

OLD = """  def update_phase3_skill_select
    tj_skill_hud_update
    if @skill_window != nil
      @skill_window.opacity = 255
      @skill_window.back_opacity = 160
      @skill_window.visible = true
    end
    if @status_window != nil and @skill_window != nil and @skill_window.visible
      @status_window.visible = false
    end
  end"""

NEW = """  def update_phase3_skill_select
    tj_skill_hud_update
    # 选中单体技能后原方法会把 @skill_window.visible 置为 false 并进入
    # 目标选择；此时不能强制显示技能窗，否则会一直盖住目标界面。
    if @skill_window != nil and @skill_window.visible
      @skill_window.opacity = 255
      @skill_window.back_opacity = 160
    end
    if @status_window != nil and @skill_window != nil and @skill_window.visible
      @status_window.visible = false
    end
  end"""


def patch_code(code: bytes) -> bytes:
    s = code.decode("utf-8")
    if "tj_skill_hud_update" not in s:
        return code
    if NEW in s:
        return code
    assert OLD in s, "update_phase3_skill_select 原文不匹配"
    s = s.replace(OLD, NEW, 1)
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
            assert _name(e) == "TianJiangSkillLayout", "命中了意外脚本: %r" % (_name(e),)
            e[2] = zlib.compress(new, 9)
            hit += 1
    assert hit == 1, "应只改到 1 个脚本，实际 %d" % hit
    out = writes(data)
    check = loads(out)
    joined = "\n".join(zlib.decompress(x[2]).decode("utf-8", "replace") for x in check)
    assert "@skill_window.visible = true\n    end" not in joined
    assert "if @skill_window != nil and @skill_window.visible" in joined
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
