#!/usr/bin/env python3
"""让所有角色静止时显示「站立帧」而不是迈步帧。

根因（两个叠加）：
1. 原版 `Game_Character` 的 `@original_pattern = 0`，而本游戏的 `Sprite_Character`
   是 `sx = @character.pattern * @cw`（没有 RPG Maker 标准的方向偏移），所以停下时
   pattern 归位到 0 —— 每行第 1 帧。行走图的第 1 帧是迈步帧。
2. 队伍跟随者 / 事件用 `@page.graphic.pattern` 把 `@original_pattern` 又写回 0，
   光改默认值对它们无效；而且只要 `pattern == original_pattern`，
   `update_stop` 就不累加 `@anime_count`，归位分支永远不触发。

修法：
· 默认值改成 1（普通角色 / 玩家）
· 归位目标统一为 `@original_pattern == 0 ? 1 : @original_pattern`
  —— 显式指定过 pattern 的事件保持原样
· 归位条件从 `@stop_count > 0` 放宽成「不在移动/跳跃」，不再依赖 stop_count
"""
import shutil
import zlib
from pathlib import Path

from rubymarshal.reader import loads
from rubymarshal.writer import writes

from paths import GAME

SCRIPTS = GAME / "Data" / "Scripts.rxdata"
STAND = "(@original_pattern == 0 ? 1 : @original_pattern)"

PATCHES = {
    b"Game_Character 1": [
        ("@original_pattern = 0", "@original_pattern = 1"),
    ],
    b"Game_Character 2": [
        (
            "      if not @step_anime and @stop_count > 0\r\n"
            "        # 还原为原来的图形\r\n"
            "        @pattern = @original_pattern\r\n"
            "      # 停止动画为 ON 并且在移动中的情况下\r\n"
            "      else\r\n"
            "        # 更新图形\r\n"
            "        @pattern = (@pattern + 1) % 4\r\n"
            "      end\r\n",
            "      if @step_anime || moving? || jumping?\r\n"
            "        # 行走动画\r\n"
            "        @pattern = (@pattern + 1) % 4\r\n"
            "      else\r\n"
            "        # 静止：归位到站立帧（pattern 0 是迈步帧，默认改用 1）\r\n"
            "        @pattern = " + STAND + "\r\n"
            "      end\r\n",
        ),
        (
            "    elsif @pattern != @original_pattern\r\n",
            "    elsif @pattern != %s\r\n" % STAND,
        ),
    ],
}


def main():
    data = loads(SCRIPTS.read_bytes())
    changed = []
    for idx, it in enumerate(data):
        name = it[1]
        if name not in PATCHES:
            continue
        code = zlib.decompress(it[2]).decode("utf-8")
        for old, new in PATCHES[name]:
            if new in code:
                continue                      # 已打过
            if code.count(old) != 1:
                raise SystemExit("%s: 期望恰好 1 处，命中 %d 处\n---\n%s"
                                 % (name.decode(), code.count(old), old))
            code = code.replace(old, new, 1)
            changed.append("%s: %s" % (name.decode(), old.strip().splitlines()[0][:60]))
        it[2] = zlib.compress(code.encode("utf-8"), 9)

    if not changed:
        print("already patched")
        return

    backup = SCRIPTS.with_suffix(".rxdata.bak-stand-pattern")
    if not backup.exists():
        shutil.copy2(SCRIPTS, backup)
    SCRIPTS.write_bytes(writes(data))

    check = loads(SCRIPTS.read_bytes())
    for it in check:
        if it[1] in PATCHES:
            code = zlib.decompress(it[2]).decode("utf-8")
            for old, new in PATCHES[it[1]]:
                assert new in code, "%s 未生效" % it[1].decode()
    print("patched:")
    for c in changed:
        print("  -", c)
    print("scripts:", len(check), "size:", SCRIPTS.stat().st_size)


if __name__ == "__main__":
    main()
