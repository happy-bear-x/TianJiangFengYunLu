# -*- coding: utf-8 -*-
"""修复旧存档/异常数据里角色 battler_name 为空导致的我方战斗站位错位。

现象：两名我方角色本应斜向站位（index0 右上、index1 左下），实际变成
一条水平线：陆孤梵的精灵锚点错成 32x32 占位图的 (16,32)，整张立绘被
向右下偏移，落到与赵梦雪同一水平线上。

根因：
  - 旧存档里陆孤梵的 @battler_name 为空字符串（角色数据库里是 lgf-zd）；
  - Sprite_Battler 初始化时按 @battler.battler_name 取位图，空文件名走
    RPG::Cache.battler("") 得到 32x32 占位图，于是 ox=16、oy=32；
  - 随后 170_Sprite_Battler 的 BattlerName 动作帧表按中文名把 bitmap
    换成 lgf-zd 等真实立绘，但不再更新 ox/oy。真实立绘 85x120（1x），
    锚点应为 (42,120)，错锚点把人物向右带 26px、向下带 88px，正好和
    赵梦雪落到同一水平线；同时 actor.width/height 也按空名返回 32。

修法：给 Game_Actor 增加 battler_name 回退读取：@battler_name 为空时
依次回退到 $data_actors[@actor_id].battler_name、动作表待机首帧，并写回
@battler_name 自愈（后续 width/height、保存也一并修正）。不改存档文件。
可重复执行。
"""
import sys
import zlib
from pathlib import Path

from rubymarshal.reader import loads
from rubymarshal.writer import writes

OLD = """  def index
    return $game_party.actors.index(self)
  end
"""

NEW = """  def index
    return $game_party.actors.index(self)
  end
  #--------------------------------------------------------------------------
  # ● 取得战斗者文件名
  #   旧存档的 @battler_name 可能为空；为空时按空名取 32x32 占位图会把
  #   Sprite_Battler 的 ox/oy 锚点定错，随后动作帧更换真实立绘也不重算，
  #   人物被整体拉偏（与我方另一人排成水平线）。这里回退到角色数据库 /
  #   动作表待机首帧并写回自愈。
  #--------------------------------------------------------------------------
  def battler_name
    name = @battler_name
    return name unless name.nil? || name.to_s.empty?
    data = $data_actors && $data_actors[@actor_id]
    fallback = data ? data.battler_name : nil
    if (fallback.nil? || fallback.to_s.empty?) &&
       defined?(Scene_BattleName) && Scene_BattleName::BattlerName
      tbl = Scene_BattleName::BattlerName[@name]
      idle = tbl && tbl["待机"]
      fallback = idle[0] if idle && !idle.empty?
    end
    if !fallback.nil? && !fallback.to_s.empty?
      @battler_name = fallback
      return fallback
    end
    name
  end
"""


def patch_text(text: str) -> str:
    if "def battler_name" in text:
        return text
    assert text.count(OLD) == 1, "Game_Actor#index anchor not unique/found"
    return text.replace(OLD, NEW, 1)


def _name(e):
    n = e[1]
    return n.decode("utf-8", "replace") if isinstance(n, bytes) else str(getattr(n, "text", n))


def patch_scripts(raw: bytes) -> bytes:
    data = loads(raw)
    hit = 0
    for e in data:
        if _name(e) != "Game_Actor":
            continue
        src = zlib.decompress(e[2]).decode("utf-8", "replace")
        crlf = "\r\n" in src
        if crlf:
            src = src.replace("\r\n", "\n")
        new = patch_text(src)
        if crlf:
            new = new.replace("\n", "\r\n")
        e[2] = zlib.compress(new.encode("utf-8"), 9)
        hit += 1
    assert hit == 1, "Game_Actor script count %d != 1" % hit
    out = writes(data)
    check = loads(out)
    src = zlib.decompress(next(e for e in check if _name(e) == "Game_Actor")[2]).decode("utf-8", "replace")
    assert "def battler_name" in src
    assert "Scene_BattleName::BattlerName" in src
    return out


def main():
    targets = sys.argv[1:]
    if not targets:
        targets = [str(Path(__file__).resolve().parents[1] / "tianjiang_game" / "Data" / "Scripts.rxdata")]
    for t in targets:
        p = Path(t)
        raw = p.read_bytes()
        out = patch_scripts(raw)
        p.write_bytes(out)
        print("patched", p, len(raw), "->", len(out))


if __name__ == "__main__":
    main()
