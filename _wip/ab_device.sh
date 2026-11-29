#!/bin/bash
# A/B 装机与截图：同一个 Bash 调用里完成连接、安装、启动、读档、截图
# （adb daemon 每次调用都会被回收，拆开就会掉线）。
# 用法：ab_device.sh <level> [first]   first = 这次安装会重解 game.zip，多等一会儿
export PATH="/usr/bin:/bin:/d/Android/SDK/platform-tools:$PATH"
export MSYS_NO_PATHCONV=1
PKG=com.tianjiang.fengyun.hd
LV=$1
FIRST=${2:-}
ROOT=/d/Android/tjfyl/_ab

"/f/app/MuMu/nx_main/MuMuManager.exe" adb -v 2 -c "connect" >/dev/null 2>&1

adb shell am force-stop $PKG
# adb install 在这台机器上会挂住；push + pm install 3 秒完成。
adb push "D:/Android/tjfyl/_ab/sharp_$LV.apk" /data/local/tmp/ab.apk 2>&1 | tail -1
adb shell pm install -r -d /data/local/tmp/ab.apk 2>&1 | tail -1
APK=$(adb shell pm path $PKG | tr -d '\r' | sed 's/^package://')
LOCAL=$(stat -c %s "$ROOT/sharp_$LV.apk")
DEV=$(adb shell "ls -l '$APK'" | awk '{print $5}')
echo "[$LV] installed=$DEV local=$LOCAL $([ "$DEV" = "$LOCAL" ] && echo MATCH || echo MISMATCH)"

adb logcat -c
adb shell am start -n $PKG/com.hatkid.mkxpz.BootstrapActivity >/dev/null 2>&1
if [ -n "$FIRST" ]; then sleep 110; else sleep 38; fi
adb exec-out screencap -p > "$ROOT/title_$LV.png"

adb shell input tap 636 530
sleep 3
adb shell input tap 350 145
sleep 1
adb shell input tap 1132 610
sleep 8
adb exec-out screencap -p > "$ROOT/shot_$LV.png"
echo "[$LV] shot $(stat -c %s "$ROOT/shot_$LV.png") bytes; ready=$(adb shell "run-as $PKG ls -a files/game" | tr -d '\r' | grep ready)"
adb logcat -d 2>/dev/null | grep -E "sharpbilinear compiled|graphics init" | tail -2
