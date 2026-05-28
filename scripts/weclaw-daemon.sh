#!/bin/bash
# WeClaw 守护脚本：启动 weclaw + caffeinate（阻止系统睡眠）
set -e

WECLAW="$HOME/.local/bin/weclaw"
CAFFEINATE="/usr/bin/caffeinate"

# 如果已有 weclaw 在跑，先停掉
$WECLAW stop 2>/dev/null || true
sleep 1

# 启动 weclaw
$WECLAW start

# 等待 weclaw 就绪
for i in {1..10}; do
    if $WECLAW status >/dev/null 2>&1; then
        break
    fi
    sleep 1
done

# 找到 weclaw 进程 PID，用 caffeinate 监控它
# 当 weclaw 退出时，caffeinate 也会退出，launchd 会自动重启
WECLAW_PID=$(pgrep -x weclaw)
if [ -n "$WECLAW_PID" ]; then
    $CAFFEINATE -i -w "$WECLAW_PID"
fi
