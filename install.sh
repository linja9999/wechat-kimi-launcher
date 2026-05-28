#!/bin/bash
#
# 微信 + Kimi Code 一键启动器 - 安装脚本
# 用法: curl -fsSL <url> | bash
#   或: bash install.sh
#

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}================================${NC}"
echo -e "${BLUE}  微信 + Kimi Code 启动器安装${NC}"
echo -e "${BLUE}================================${NC}"
echo ""

# 检查系统
if [[ "$OSTYPE" != "darwin"* ]]; then
    echo -e "${RED}❌ 当前仅支持 macOS${NC}"
    exit 1
fi

# 检查 Kimi Code
if ! command -v kimi &> /dev/null; then
    echo -e "${RED}❌ 未找到 Kimi Code CLI${NC}"
    echo "请先安装 Kimi Code:"
    echo "  https://platform.moonshot.cn/docs/code/cli"
    exit 1
fi

echo -e "${GREEN}✅ Kimi Code 已安装${NC}"

# 安装/更新 weclaw
WECLAW_VERSION="0.7.1"
WECLAW_URL="https://ghproxy.net/https://github.com/fastclaw-ai/weclaw/releases/download/v${WECLAW_VERSION}/weclaw_darwin_amd64"
WECLAW_BIN="$HOME/.local/bin/weclaw"

echo ""
echo -e "${BLUE}📥 安装 WeClaw...${NC}"
mkdir -p "$HOME/.local/bin"

curl -fsSL "$WECLAW_URL" -o "$WECLAW_BIN" || {
    echo -e "${RED}❌ 下载失败，尝试直连...${NC}"
    WECLAW_URL="https://github.com/fastclaw-ai/weclaw/releases/download/v${WECLAW_VERSION}/weclaw_darwin_amd64"
    curl -fsSL "$WECLAW_URL" -o "$WECLAW_BIN"
}

chmod +x "$WECLAW_BIN"
echo -e "${GREEN}✅ WeClaw 安装完成${NC}"

# 创建配置
echo ""
echo -e "${BLUE}⚙️  创建配置...${NC}"
mkdir -p "$HOME/.weclaw"

cat > "$HOME/.weclaw/config.json" << EOF
{
  "default_agent": "kimi",
  "save_dir": "$HOME/.weclaw/downloads",
  "agents": {
    "kimi": {
      "type": "acp",
      "command": "$HOME/.local/bin/kimi",
      "args": ["acp"]
    }
  }
}
EOF

echo -e "${GREEN}✅ 配置已创建${NC}"

# 安装启动器脚本
echo ""
echo -e "${BLUE}📦 安装启动器...${NC}"

LAUNCHER_BIN="$HOME/.local/bin/wechat-kimi"
LAUNCHER_URL="https://raw.githubusercontent.com/YOUR_USERNAME/wechat-kimi-launcher/main/bin/wechat-kimi"

curl -fsSL "$LAUNCHER_URL" -o "$LAUNCHER_BIN" 2>/dev/null || {
    echo -e "${YELLOW}⚠️  网络下载失败，使用本地版本${NC}"
    cat > "$LAUNCHER_BIN" << 'LAUNCHER_EOF'
#!/bin/bash
# 微信 + Kimi Code 一键启动器
# 完整版本请手动安装

WECLAW="$HOME/.local/bin/weclaw"

case "${1:-start}" in
    start|s) "$WECLAW" start ;;
    stop|x) "$WECLAW" stop ;;
    restart|r) "$WECLAW" restart ;;
    status|st) "$WECLAW" status ;;
    login|l) "$WECLAW" login ;;
    logs) tail -n 50 "$HOME/.weclaw/weclaw.log" ;;
    logs-f|lf) tail -f "$HOME/.weclaw/weclaw.log" ;;
    *) echo "用法: wechat-kimi [start|stop|restart|status|login|logs|logs-f]" ;;
esac
LAUNCHER_EOF
}

chmod +x "$LAUNCHER_BIN"

# 添加到 PATH
if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
    echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bash_profile"
    echo -e "${YELLOW}⚠️  已添加 PATH 到 .bash_profile，请运行: source ~/.bash_profile${NC}"
fi

echo -e "${GREEN}✅ 启动器安装完成${NC}"

# 创建桌面快捷方式
echo ""
echo -e "${BLUE}🖥️  创建桌面快捷方式...${NC}"

APP_DIR="$HOME/.local/share/wechat-kimi/WeChat-Kimi-QuickStart.app"
mkdir -p "$APP_DIR/Contents/MacOS"

cat > "$APP_DIR/Contents/MacOS/applet" << 'APPLET_EOF'
#!/bin/bash
USER_HOME="$HOME"
WECLAW_BIN="$USER_HOME/.local/bin/weclaw"

if [ ! -f "$WECLAW_BIN" ]; then
    osascript -e 'display alert "错误" message "未找到 weclaw"'
    exit 1
fi

if "$WECLAW_BIN" status >/dev/null 2>&1; then
    choice=$(osascript -e 'set btn to button returned of (display dialog "WeClaw 已在运行" buttons {"查看日志","停止服务","取消"} default button "查看日志")')
    case "$choice" in
        "查看日志") osascript -e 'tell app "Terminal" to do script "tail -f ~/.weclaw/weclaw.log"' ;;
        "停止服务") "$WECLAW_BIN" stop ; osascript -e 'display notification "已停止" with title "微信Kimi"' ;;
    esac
else
    osascript -e 'tell app "Terminal" to do script "echo \"🚀 启动 WeClaw...\"; ~/.local/bin/wechat-kimi start"'
    sleep 2
    if "$WECLAW_BIN" status >/dev/null 2>&1; then
        osascript -e 'display notification "启动成功！" with title "微信Kimi"'
    fi
fi
APPLET_EOF

chmod +x "$APP_DIR/Contents/MacOS/applet"

cat > "$APP_DIR/Contents/Info.plist" << 'PLIST_EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>applet</string>
<key>CFBundleIdentifier</key><string>com.user.wechat-kimi</string>
<key>CFBundleName</key><string>微信Kimi一键启动</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>1.0</string>
<key>LSMinimumSystemVersion</key><string>10.10</string>
</dict></plist>
PLIST_EOF

ln -sf "$APP_DIR" "$HOME/Desktop/微信Kimi一键启动.app"
echo -e "${GREEN}✅ 桌面快捷方式已创建${NC}"

# 完成
echo ""
echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}  安装完成！${NC}"
echo -e "${GREEN}================================${NC}"
echo ""
echo "使用方法:"
echo "  1. 命令行: wechat-kimi [start|stop|status|logs]"
echo "  2. 双击桌面「微信Kimi一键启动.app」"
echo ""
echo "首次使用需要登录:"
echo "  wechat-kimi login"
echo "  然后用微信扫描二维码"
echo ""
