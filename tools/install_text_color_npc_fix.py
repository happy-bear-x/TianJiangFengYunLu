# -*- coding: utf-8 -*-
"""闪避/暴击配色对调 + 彩蛋 NPC 换掉主角脸（三支线通用的纯函数）。

可当模块用：patch_scripts(raw_bytes) -> new_bytes，也可命令行直接改本工作区的
tianjiang_game/Data/Scripts.rxdata。
"""
import re
import sys
import zlib
from pathlib import Path

from rubymarshal.reader import loads
from rubymarshal.writer import writes

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent

OLD_HEAD = (
    '       if damage_string == "闪避"\r\n'
    '        ##############这里改颜色\r\n'
    '        bitmap.font.size = 20\r\n'
    '        bitmap.font.color.set(255, 0, 0)\r\n'
    '      else\r\n'
    '      bitmap.font.color.set(0, 0, 0)\r\n'
    '      end\r\n'
)
NEW_HEAD = (
    '       if damage_string == "闪避"\r\n'
    '        bitmap.font.size = 20\r\n'
    '      end\r\n'
    '      bitmap.font.color.set(0, 0, 0)\r\n'
)

OLD_FILL = (
    '      if value.is_a?(Numeric) and value < 0\r\n'
    '        bitmap.font.color.set(0, 0, 255)\r\n'
    '      else\r\n'
    '        bitmap.font.color.set(255, 0, 0)\r\n'
    '      end\r\n'
)
NEW_FILL = (
    '      if value.is_a?(Numeric) and value < 0\r\n'
    '        bitmap.font.color.set(0, 0, 255)\r\n'
    '      elsif damage_string == "闪避"\r\n'
    '        bitmap.font.color.set(255, 255, 255)\r\n'
    '      else\r\n'
    '        bitmap.font.color.set(255, 0, 0)\r\n'
    '      end\r\n'
)

OLD_CRIT = (
    '        bitmap.font.color.set(255, 255, 255)\r\n'
    '        bitmap.draw_text(0, 0, 160, 20, "暴击", 1)\r\n'
)
NEW_CRIT = (
    '        bitmap.font.color.set(255, 0, 0)\r\n'
    '        bitmap.draw_text(0, 0, 160, 20, "暴击", 1)\r\n'
)

OLD_NPC = 'NPC_SPRITE = "郑明"'
NEW_NPC = 'NPC_SPRITE = "无极道人"'


def patch_code(code: bytes) -> bytes:
    s = code.decode("utf-8")
    if "Arial Black" in s and "暴击" in s:
        assert OLD_HEAD in s and OLD_FILL in s and OLD_CRIT in s, "185 伤害显示 原文不匹配"
        s = s.replace(OLD_HEAD, NEW_HEAD, 1).replace(OLD_FILL, NEW_FILL, 1).replace(OLD_CRIT, NEW_CRIT, 1)
        return s.encode("utf-8")
    if "NPC_SPRITE" in s and "WuxiaEasterEggs" in s:
        assert OLD_NPC in s, "203 彩蛋 NPC 原文不匹配"
        s = s.replace(OLD_NPC, NEW_NPC, 1)
        return s.encode("utf-8")
    return code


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
    assert hit == 2, "应只改到 2 个脚本，实际 %d" % hit
    out = writes(data)
    # 复核
    check = loads(out)
    got = [zlib.decompress(x[2]) for x in check]
    joined = b"\n".join(got).decode("utf-8", "replace")
    assert 'elsif damage_string == "闪避"' in joined
    assert 'NPC_SPRITE = "无极道人"' in joined
    assert 'bitmap.font.color.set(255, 0, 0)\r\n        bitmap.draw_text(0, 0, 160, 20, "暴击", 1)' in joined
    return out


def main():
    targets = sys.argv[1:] or [str(ROOT / "tianjiang_game" / "Data" / "Scripts.rxdata")]
    for t in targets:
        p = Path(t)
        raw = p.read_bytes()
        p.write_bytes(patch_scripts(raw))
        print("patched", p, len(raw), "->", p.stat().st_size)


if __name__ == "__main__":
    main()
