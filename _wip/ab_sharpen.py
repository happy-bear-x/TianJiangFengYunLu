#!/usr/bin/env python3
"""A/B 出包：把 mkxp.json 的 hdSharpen 设成指定值，重打 core.zip，gradle 出包。

只动 core.zip（mkxp.json 在里面）；game.zip 不受锐度影响，沿用工作区现有的那份。
用法（仓库根目录）：python _wip/ab_sharpen.py -0.5
"""
import re
import shutil
import subprocess
import sys
import time
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED

REPO = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(REPO / "tools"))
from build_game_zip import CORE, CORE_FILES, GAME  # noqa: E402

OUT_DIR = REPO.parent / "_ab"
ANCHOR = '"hdSharpFinal": true,'


def main():
    level = sys.argv[1]
    float(level)
    assert -1.0 <= float(level) <= 1.0, "hdSharpen must be in [-1, 1]"

    cfg = GAME / "mkxp.json"
    raw = open(cfg, encoding="utf-8", newline="").read()
    existing = re.search(r'"hdSharpen":\s*[-0-9.]+', raw)
    if existing:
        patched = raw[:existing.start()] + '"hdSharpen": %s' % level + raw[existing.end():]
    else:
        assert raw.count(ANCHOR) == 1, "anchor not found exactly once"
        patched = raw.replace(ANCHOR, ANCHOR + '\n  "hdSharpen": %s,' % level)

    OUT_DIR.mkdir(exist_ok=True)
    try:
        open(cfg, "w", encoding="utf-8", newline="").write(patched)

        tmp = CORE.with_suffix(".zip.tmp")
        with ZipFile(tmp, "w", ZIP_DEFLATED, compresslevel=9) as z:
            for name in CORE_FILES:
                z.write(GAME / name, name)
        tmp.replace(CORE)
        with ZipFile(CORE) as z:
            served = z.read("mkxp.json").decode("utf-8")
        assert '"hdSharpen": %s' % level in served, "core.zip does not carry the level"
        print("core.zip ok, hdSharpen =", level, "bytes", CORE.stat().st_size)

        t0 = time.time()
        r = subprocess.run(
            ["cmd", "/c", "gradlew.bat", "clean", "assembleDebug", "--console=plain"],
            cwd=str(REPO), capture_output=True, text=True, errors="replace")
        tail = "\n".join((r.stdout + r.stderr).strip().splitlines()[-6:])
        print("gradle exit", r.returncode, "in %.0fs" % (time.time() - t0))
        print(tail)
        if r.returncode != 0:
            sys.exit(1)

        apk = REPO / "app" / "build" / "outputs" / "apk" / "debug" / "app-debug.apk"
        dst = OUT_DIR / ("sharp_%s.apk" % level)
        shutil.copy2(apk, dst)
        print("APK", dst, "bytes", dst.stat().st_size)
    finally:
        open(cfg, "w", encoding="utf-8", newline="").write(raw)
        print("mkxp.json restored")


if __name__ == "__main__":
    main()
