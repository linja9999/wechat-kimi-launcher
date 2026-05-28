#!/bin/bash
# WeClaw 定时发消息脚本
# 用法: weclaw-cron.sh "消息内容"

TO="YOUR_WECHAT_ID@im.wechat"
TEXT="${1:-定时提醒}"

curl -s -X POST http://127.0.0.1:18011/api/send \
  -H "Content-Type: application/json" \
  -d "{\"to\":\"$TO\",\"text\":\"$TEXT\"}" \
  -o /dev/null -w "%{http_code}\n"
