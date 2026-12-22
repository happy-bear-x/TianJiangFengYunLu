# -*- coding: utf-8 -*-
"""注入 TJ_MainQuest（紧挨 Main 之前，位于所有原脚本与既有注入脚本之后）。

目的：给没有地图/任务提示的游戏加上主线指引——地图右上角常驻当前目标
提示条（点击展开详情），并在菜单「任务」页第一项动态显示主线详情。
完全只读游戏进度（变量1/26/101 与开关101..213、226..256），不改原事件。
详见 tools/tianjiang_main_quest.rb 头部注释。

可重复执行；旧版本同名条目会先移除再插入。
"""
import sys
import zlib
from pathlib import Path

from rubymarshal.reader import loads
from rubymarshal.writer import writes

NAME = b"TJ_MainQuest"
MAGIC = 99000022


def _name(e):
    n = e[1]
    return n.decode("utf-8", "replace") if isinstance(n, bytes) else str(getattr(n, "text", n))


def patch_scripts(raw: bytes, source: bytes = None) -> bytes:
    if source is None:
        source = (Path(__file__).with_name("tianjiang_main_quest.rb")).read_bytes()
    text = source.decode("utf-8")
    assert "module TJMainQuest" in text
    assert "TJMainQuest.on_map_start" in text
    assert "TJMainQuest.handle_tap" in text
    assert "def self.resolve" in text

    data = loads(raw)
    # 统一按字符串名过滤：合并分支后 name 可能是 RubyString，
    # 直接用 != bytes 比较会误删其它脚本条目。
    data = [e for e in data if _name(e) != "TJ_MainQuest"]

    main_i = next(i for i, e in enumerate(data) if _name(e) == "Main")
    data.insert(main_i, [MAGIC, NAME, zlib.compress(source, 9)])
    out = writes(data)

    check = loads(out)
    names = [_name(e) for e in check]
    assert names.count("TJ_MainQuest") == 1
    assert names[-2] == "TJ_MainQuest" and names[-1] == "Main", names[-4:]
    joined = "\n".join(zlib.decompress(e[2]).decode("utf-8", "replace") for e in check)
    for anchor in ("class Game_Party", "class Scene_Map", "module TJTouch",
                   "def self.briefing_text", "TJMainQuest.briefing_text(info)"):
        assert anchor in joined, "missing anchor: " + anchor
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
