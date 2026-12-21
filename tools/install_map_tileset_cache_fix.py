# -*- coding: utf-8 -*-
"""进/出房间不再重新解码大尺寸 HD 图块集（Spriteset_Map#dispose 不释放共享位图）。

根因（实机探针，MuMu HD 包）：
  Scene_Map#transfer_player 每次换图都会 @spriteset.dispose 再 Spriteset_Map.new。
  原版 Spriteset_Map#dispose 会 dispose @tilemap.tileset 与 6 个 autotiles 位图；
  RPG::Cache.load_bitmap 检测到 disposed? 后只能重新 PNG 解码。
  HD 版所有城镇/房间共用 Tilesets/TJFYL.png（2x AA RGBA 512×18200，9.85MB），
  单次解码实测 1.62s：进出房间 transfer_player 共 1.76s，其中 1.63s 在解码。

修法：
  Spriteset_Map#dispose 只 @tilemap.dispose()（释放 Tilemap 自己的 atlas/GL 资源），
  不再 dispose tileset / autotiles 位图，保留在 RPG::Cache 里跨地图、跨场景复用；
  Tilemap 重新 setTileset/autotiles 会正常重建 atlas。
  RPG::Cache.clear（开场/结局动画）仍会丢弃缓存对象，由 GC 回收。

验证：见 _wip/tj_debug_transfer_timing.rb（探针）；换图两次的
  Cache.load_bitmap Graphics/Tilesets/TJFYL 由 1.62s → 0.000s。
"""
from pathlib import Path
import zlib

from rubymarshal.reader import loads
from rubymarshal.writer import writes

OLD = """    # 释放元件地图
    @tilemap.tileset.dispose
    for i in 0..6
      @tilemap.autotiles[i].dispose
    end
    @tilemap.dispose"""

NEW = """    # 释放元件地图（tileset / autotiles 位图保留在 RPG::Cache 中跨地图复用，
    # 不 dispose：HD 图块集重新 PNG 解码一次约 1.6s；Tilemap 自身 atlas 照常释放）
    @tilemap.dispose"""

SCRIPT_NAME = "Spriteset_Map"


def patch_code(code: bytes) -> bytes:
    src = code.decode("utf-8")
    crlf = "\r\n" in src
    s = src.replace("\r\n", "\n")
    if NEW in s:
        return code
    if OLD not in s:
        raise AssertionError("Spriteset_Map#dispose 原文不匹配")
    s = s.replace(OLD, NEW, 1)
    if crlf:
        s = s.replace("\n", "\r\n")
    return s.encode("utf-8")


def patch_scripts(raw: bytes) -> bytes:
    data = loads(raw)
    hit = 0
    for entry in data:
        name = entry[1]
        nm = name.decode("utf-8", "replace") if isinstance(name, bytes) else str(getattr(name, "text", name))
        if nm != SCRIPT_NAME:
            continue
        code = zlib.decompress(entry[2])
        new_code = patch_code(code)
        if new_code != code:
            entry[2] = zlib.compress(new_code, 9)
            hit += 1
    assert hit == 1, "expected exactly 1 Spriteset_Map patched, got %d" % hit
    return writes(data)


def main():
    root = Path(__file__).resolve().parent.parent
    p = root / "tianjiang_game" / "Data" / "Scripts.rxdata"
    raw = p.read_bytes()
    out = patch_scripts(raw)
    if out != raw:
        p.write_bytes(out)
        print("patched", p)
    else:
        print("already patched", p)


if __name__ == "__main__":
    main()
