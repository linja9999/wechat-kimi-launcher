# WeChat Kimi Launcher

微信 + Kimi Code 一键启动器，让你在 macOS 上通过命令行或桌面图标快速管理 WeClaw 服务，实现微信与 AI 的无缝对接。

---

## 🚀 使用方法

### 方式 1：命令行（推荐）

```bash
wechat-kimi        # 启动服务
wechat-kimi s      # 同上（简写）
wechat-kimi x      # 停止服务
wechat-kimi r      # 重启服务
wechat-kimi st     # 查看状态
wechat-kimi l      # 重新登录微信
wechat-kimi logs   # 查看最近日志
wechat-kimi lf     # 实时查看日志
```

### 方式 2：双击桌面图标

**微信Kimi一键启动.app**（在桌面上）

- 如果服务未运行 → 自动启动并打开终端
- 如果服务已运行 → 弹出菜单：查看日志 / 停止服务 / 取消

---

## 📦 安装

### 一键安装

```bash
curl -fsSL https://raw.githubusercontent.com/YOUR_USERNAME/wechat-kimi-launcher/main/install.sh | bash
```

### 手动安装

1. 确保已安装 [Kimi Code CLI](https://platform.moonshot.cn/docs/code/cli)
2. 下载 `install.sh` 并运行：`bash install.sh`
3. 安装完成后，运行 `source ~/.bash_profile` 使 PATH 生效

---

## 📋 首次使用流程

```bash
# 1. 确保已登录微信（只需一次）
wechat-kimi login
# 然后用微信扫描终端里的二维码

# 2. 启动服务
wechat-kimi start

# 3. 在微信里找到「ClawBot」，发消息测试
```

---

## 🔧 故障排查

| 问题 | 解决 |
|------|------|
| ret=-2 错误 | 登录态过期，运行 `wechat-kimi login` 重新扫码 |
| 服务启动失败 | `wechat-kimi logs` 查看错误日志 |
| 找不到命令 | 运行 `source ~/.bash_profile` |
| 微信不回复 | 检查微信 ClawBot 插件是否启用 |

---

## 📁 项目结构

```
wechat-kimi-launcher/
├── bin/
│   └── wechat-kimi              # 主启动器脚本
├── apps/
│   ├── WeChat-Kimi-Launcher.app/     # 桌面启动器（打开终端）
│   └── WeChat-Kimi-QuickStart.app/   # 桌面快速启动（智能判断）
├── scripts/
│   ├── weclaw-daemon.sh       # 守护进程脚本（防睡眠）
│   ├── weclaw-cron.sh         # 定时消息脚本
│   ├── weclaw-quote-bot.py    # 微信读书金句机器人
│   └── extract_doc_text.py    # 文档文本提取工具
├── install.sh                 # 一键安装脚本
└── README.md
```

---

## 💾 备份/迁移

所有配置都在 `~/.weclaw/` 目录，复制到新电脑即可：

```bash
# 备份
cp -r ~/.weclaw ~/Desktop/weclaw-backup

# 新电脑上恢复
cp -r ~/Desktop/weclaw-backup ~/.weclaw
```

---

## 🔗 依赖

- [Kimi Code CLI](https://platform.moonshot.cn/docs/code/cli) — AI 代码助手
- [WeClaw](https://github.com/fastclaw-ai/weclaw) — 微信机器人服务
- macOS 10.10+

---

## 📄 License

MIT
