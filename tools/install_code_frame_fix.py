# -*- coding: utf-8 -*-
"""菜单整屏背景图改为代码画线（纯函数补丁，main / optimized-hd 通用）。

- 注入 TJ_CodeFrame（tools/tianjiang_code_frame.rb），放在 Main 之前。
- 把整屏 UI 背景图引用替换为代码绘制的位图：
    wupin (5) / wupinshiyong (3) / chuandai (1) / 更换栏 (1)
    状态 (菜单 1 + 战斗 1) / jineng (2) / 买 (2) / 卖 (2) / 输入 (4)
- TianJiangEquipTextFix 的 Window_zhuangbei#refresh 不再 blt wupinshiyong
  整图，改为 TianJiangCodeFrame.paint_wupinshiyong_contents(contents)。
- 战斗内的状态/物品背景原先被 install_battle_align 额外右移 $tj_ui_shift；
  改为代码位图后全屏位图不再需要平移（状态用 640 居中版），同步把
  `@back.x = 0 + ($tj_ui_shift || 0)` 改回 0。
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

EQUIP_BG_OLD = """    # Opaque panel background (same art as Graphics/Pictures/wupinshiyong.png).
    begin
      background = RPG::Cache.picture("wupinshiyong")
      self.contents.blt(0, 0, background,
                        Rect.new(16, 16, self.width - 32, self.height - 32))
    rescue
    end"""

EQUIP_BG_NEW = """    # Opaque panel background drawn in code (same layout as the old picture).
    TianJiangCodeFrame.paint_wupinshiyong_contents(self.contents)"""

BATTLE_X_OLD = "@back.x = 0 + ($tj_ui_shift || 0)"
BATTLE_X_NEW = "@back.x = 0"

PIC_REPLACEMENTS = [
    ('RPG::Cache.picture("wupin")', "TianJiangCodeFrame.wupin_bitmap"),
    ('RPG::Cache.picture("wupinshiyong")', "TianJiangCodeFrame.wupinshiyong_bitmap"),
    ('RPG::Cache.picture("chuandai")', "TianJiangCodeFrame.chuandai_bitmap"),
    ('RPG::Cache.picture("更换栏")', "TianJiangCodeFrame.genghuanlan_bitmap"),
    ('RPG::Cache.picture("jineng")', "TianJiangCodeFrame.jineng_bitmap"),
    ('RPG::Cache.picture("买")', "TianJiangCodeFrame.mai_bitmap"),
    ('RPG::Cache.picture("卖")', "TianJiangCodeFrame.sell_bitmap"),
    ('RPG::Cache.picture("输入")', "TianJiangCodeFrame.shuru_bitmap"),
]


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

    for e in data:
        n = _name(e)
        code = zlib.decompress(e[2]).decode("utf-8", "replace")
        crlf = "\r\n" in code
        if crlf:
            code = code.replace("\r\n", "\n")

        # Scene_Battle 的「状态」要按 640 居中版绘制
        if n == "Scene_Battle 3新":
            code = code.replace('RPG::Cache.picture("状态")',
                                "TianJiangCodeFrame.zhuangtai_center_bitmap")
            code = code.replace(BATTLE_X_OLD, BATTLE_X_NEW)
        elif n == "●Scene_status":
            code = code.replace('RPG::Cache.picture("状态")',
                                "TianJiangCodeFrame.zhuangtai_bitmap")

        # 装备对象窗把面板画进 contents（不透明底）；先处理整块，
        # 否则里面的 wupinshiyong 图片引用会被下面的通用替换先改掉。
        if n == "TianJiangEquipTextFix":
            if EQUIP_BG_OLD in code:
                code = code.replace(EQUIP_BG_OLD, EQUIP_BG_NEW)
            assert EQUIP_BG_NEW in code, "Window_zhuangbei 背景块未替换"

        # 其余整屏背景图直接换代码位图
        for old, new in PIC_REPLACEMENTS:
            if old in code:
                code = code.replace(old, new)

        if crlf:
            code = code.replace("\n", "\r\n")
        e[2] = zlib.compress(code.encode("utf-8"), 9)

    main_i = next(i for i, e in enumerate(data) if _name(e) == "Main")
    data.insert(main_i, [MAGIC, NAME, zlib.compress(source, 9)])
    out = writes(data)

    check = loads(out)
    names = [_name(e) for e in check]
    assert names.count("TJ_CodeFrame") == 1
    assert names[-2] == "TJ_CodeFrame" and names[-1] == "Main", names[-4:]
    joined = "\n".join(zlib.decompress(e[2]).decode("utf-8", "replace") for e in check)

    # 旧图片引用全部清除
    for old in ['RPG::Cache.picture("wupin")', 'RPG::Cache.picture("wupinshiyong")',
                'RPG::Cache.picture("chuandai")', 'RPG::Cache.picture("更换栏")',
                'RPG::Cache.picture("状态")', 'RPG::Cache.picture("jineng")',
                'RPG::Cache.picture("买")', 'RPG::Cache.picture("卖")',
                'RPG::Cache.picture("输入")']:
        assert old not in joined, "残留图片引用: " + old

    expected = {
        "TianJiangCodeFrame.wupin_bitmap": 5,
        "TianJiangCodeFrame.wupinshiyong_bitmap": 3,
        "TianJiangCodeFrame.paint_wupinshiyong_contents": 1,
        "TianJiangCodeFrame.chuandai_bitmap": 1,
        "TianJiangCodeFrame.genghuanlan_bitmap": 1,
        "TianJiangCodeFrame.zhuangtai_bitmap": 1,
        "TianJiangCodeFrame.zhuangtai_center_bitmap": 1,
        "TianJiangCodeFrame.jineng_bitmap": 2,
        "TianJiangCodeFrame.mai_bitmap": 2,
        "TianJiangCodeFrame.sell_bitmap": 2,
        "TianJiangCodeFrame.shuru_bitmap": 4,
    }
    for key, cnt in expected.items():
        got = joined.count(key)
        assert got == cnt, "引用数不对 %s: %d != %d" % (key, got, cnt)
    assert BATTLE_X_OLD not in joined, "战斗背景仍被额外平移"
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
