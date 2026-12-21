# -*- coding: utf-8 -*-
"""注入 TJ_MenuMapCache（紧挨 Main 之前，位于所有原脚本与既有注入脚本之后）。

目的：菜单/结束画面复用地图 Spriteset_Map，不再每次打开/关闭菜单时销毁并
重新 PNG 解码 HD 图块集（TJFYL.png 512x18200 RGBA 约 1.6s），消除按 B 后
的明显停顿。详见 tools/tianjiang_menu_map_cache.rb 头部注释。

可重复执行；旧版本同名条目会先移除再插入。
"""
import sys
import zlib
from pathlib import Path

from rubymarshal.reader import loads
from rubymarshal.writer import writes

NAME = b"TJ_MenuMapCache"
MAGIC = 99000021


def _name(e):
    n = e[1]
    return n.decode("utf-8", "replace") if isinstance(n, bytes) else str(getattr(n, "text", n))


def patch_scripts(raw: bytes, source: bytes = None) -> bytes:
    if source is None:
        source = (Path(__file__).with_name("tianjiang_menu_map_cache.rb")).read_bytes()
    text = source.decode("utf-8")
    assert "module TJMenuMapCache" in text
    assert "TJMenuMapCache.put(self)" in text
    assert "def tj_menu_cache_raw_dispose" in text

    data = loads(raw)
    # 统一按字符串名过滤：合并分支后 name 可能是 RubyString，
    # 直接用 != bytes 比较会误删其它脚本条目（踩过）。
    data = [e for e in data if _name(e) != "TJ_MenuMapCache"]

    main_i = next(i for i, e in enumerate(data) if _name(e) == "Main")
    data.insert(main_i, [MAGIC, NAME, zlib.compress(source, 9)])
    out = writes(data)

    check = loads(out)
    names = [_name(e) for e in check]
    assert names.count("TJ_MenuMapCache") == 1
    assert names[-2] == "TJ_MenuMapCache" and names[-1] == "Main", names[-4:]
    joined = "\n".join(zlib.decompress(e[2]).decode("utf-8", "replace") for e in check)
    for anchor in ("class Scene_Menu", "class Scene_End", "class Scene_Title",
                   "class Spriteset_Map", "TJMenuMapCache.take"):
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
