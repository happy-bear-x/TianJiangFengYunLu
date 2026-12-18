# -*- coding: utf-8 -*-
"""物品/装备界面改用代码画边框 + 修正说明文字压线（纯函数补丁）。

- 注入 TJ_CodeFrame（tools/tianjiang_code_frame.rb），放在 Main 之前。
- 把脚本里 5 处 `RPG::Cache.picture("wupin")` 换成 `TianJiangCodeFrame.wupin_bitmap`
  （Scene_Item / Scene_Item2 / Scene_Battle 物品相关）。
- TJ_CodeFrame 同时重开 Window_Help_Self#draw_tj_help：按代码画线的同一组
  y 坐标排版（首行顶 390，下边线 470），3 行正文+页脚不越界。
"""
import sys
import zlib
from pathlib import Path

from rubymarshal.reader import loads
from rubymarshal.writer import writes

NAME = b"TJ_CodeFrame"
MAGIC = 99000020
OLD_PIC = 'RPG::Cache.picture("wupin")'
NEW_PIC = "TianJiangCodeFrame.wupin_bitmap"


def _name(e):
    n = e[1]
    return n.decode("utf-8", "replace") if isinstance(n, bytes) else str(getattr(n, "text", n))


def patch_scripts(raw: bytes, source: bytes = None) -> bytes:
    if source is None:
        source = (Path(__file__).with_name("tianjiang_code_frame.rb")).read_bytes()
    data = loads(raw)
    # 注意：合并进来的 optimized 脚本 name 可能是 RubyString，不能用
    # `e[1] != NAME`（RubyString 的 != bytes 行为异常会误删条目），统一走 _name()。
    data = [e for e in data if _name(e) != "TJ_CodeFrame"]
    replaced = 0
    for e in data:
        code = zlib.decompress(e[2]).decode("utf-8")
        if OLD_PIC not in code:
            continue
        n = code.count(OLD_PIC)
        replaced += n
        e[2] = zlib.compress(code.replace(OLD_PIC, NEW_PIC).encode("utf-8"), 9)
    assert replaced in (0, 5), "wupin 背景引用数应为 5，实际替换 %d" % replaced
    main_i = next(i for i, e in enumerate(data) if _name(e) == "Main")
    data.insert(main_i, [MAGIC, NAME, zlib.compress(source, 9)])
    out = writes(data)
    check = loads(out)
    names = [_name(e) for e in check]
    assert names[-2] == "TJ_CodeFrame" and names[-1] == "Main", names[-4:]
    joined = "\n".join(zlib.decompress(e[2]).decode("utf-8", "replace") for e in check)
    assert "TianJiangCodeFrame.wupin_bitmap" in joined
    assert OLD_PIC not in joined
    assert joined.count(NEW_PIC) == 5
    return out


def main():
    targets = sys.argv[1:] or [
        str(Path(__file__).resolve().parents[1] / "tianjiang_game" / "Data" / "Scripts.rxdata")
    ]
    for t in targets:
        p = Path(t)
        raw = p.read_bytes()
        out = patch_scripts(raw)
        p.write_bytes(out)
        print("patched", p, len(raw), "->", len(out))


if __name__ == "__main__":
    main()
