<h1 align="center">
  <img src="logo.svg" width="48" height="48" alt="AI灵动岛 Logo（像素喷火龙）" valign="middle">&nbsp;
  AI灵动岛 · AI Dynamic Island
</h1>
<p align="center">
  <b>MacBook 刘海区实时 AI 编码 Agent 状态（AIIsland / ai-island）</b><br>
  <a href="#安装">安装</a> •
  <a href="#功能特性">功能</a> •
  <a href="#支持的工具">支持的工具</a> •
  <a href="#从源码构建">构建</a><br>
  <a href="README.md">English</a> | 简体中文
</p>

---

<p align="center">
  <img src="docs/images/notch-panel.png" width="700" alt="AI灵动岛 面板预览">
</p>

## 这是什么应用？

**AI灵动岛**（英文界面 **AI Dynamic Island**）为显示名。Swift 包名为 **AIIsland**；会话持久化在 **`~/.ai-island`**，Unix socket 为 **`/tmp/ai-island-<uid>.sock`**，Hook 使用 **`~/.claude/hooks/ai-island-hook.sh`** 与 **`ai-island-bridge`**。可用环境变量 **`AI_ISLAND_SOCKET_PATH`** 覆盖 socket。

通过 Unix socket IPC 连接 **9 种 AI 编码工具**，在刘海面板中展示会话状态、工具调用、权限请求等；可选绿色像素喷火龙 **Pyro** 或自选图片作为吉祥物。

## 功能特性

- **刘海原生 UI** — 从 MacBook 刘海处展开，空闲时自动收起
- **紧凑栏状态** — 收起时左侧为像素宠物 + 本地化状态文案（如「空闲」）及可选摘要；不在文字旁再放 SF Symbol，避免与宠物挤在一起
- **流畅度** — 展开面板侧去掉常驻粒子与多会话卡片的持续扫光动画，减轻 CPU/GPU；仍卡时可到设置 → 角色里调低「动画速度」
- **支持 9 种 AI 工具** — Claude Code、Codex、Gemini CLI、Cursor、Copilot、Qoder、Factory、CodeBuddy、OpenCode
- **实时状态追踪** — 查看活跃会话、工具调用和 AI 回复
- **权限管理** — 直接在面板上审批/拒绝工具权限请求
- **待操作时的可见性** — 处于权限审批、问答或计划审核时：与其它卡片一致的展开动画；即使开启「全屏时隐藏」或「无会话时隐藏」也会显示面板；自动前置窗口；点击面板外不会误收起（含计划审核）
- **问题回答** — 无需离开当前应用即可回答 Agent 的问题
- **像素风角色** — 每个 AI 工具有专属动画；另有 **Pyro**（绿色像素喷火龙，按任务状态切换动作），或在设置 → 角色里用 **自选图**（PNG/JPEG/WebP 或 **GIF 动图**）；小像素图放大时仍保持锐利
- **一键跳转** — 点击会话直接跳转到对应的终端标签页或 IDE 窗口
- **智能通知抑制** — 标签页级终端检测：只在你正在看该会话的标签页时抑制通知，而不是整个终端应用
- **音效提示** — 可选的 8-bit 风格音效通知
- **自动安装 Hook** — 自动为所有检测到的 CLI 工具配置 hooks，支持自动修复和版本追踪
- **中英双语** — 支持中文和英文，自动跟随系统语言
- **多显示器** — 支持外接显示器，自动检测刘海屏幕

## 支持的工具

| | 工具 | 事件 | 跳转 | 状态 |
|:---:|------|------|------|------|
| <img src="docs/images/mascots/claude.gif" width="28"> | <img src="Sources/CodeIsland/Resources/cli-icons/claude.png" width="16"> Claude Code | 13 | 终端标签页 | 完整 |
| <img src="docs/images/mascots/codex.gif" width="28"> | <img src="Sources/CodeIsland/Resources/cli-icons/codex.png" width="16"> Codex | 3 | 终端 | 基础 |
| <img src="docs/images/mascots/gemini.gif" width="28"> | <img src="Sources/CodeIsland/Resources/cli-icons/gemini.png" width="16"> Gemini CLI | 6 | 终端 | 完整 |
| <img src="docs/images/mascots/cursor.gif" width="28"> | <img src="Sources/CodeIsland/Resources/cli-icons/cursor.png" width="16"> Cursor | 10 | IDE | 完整 |
| <img src="docs/images/mascots/copilot.gif" width="28"> | <img src="Sources/CodeIsland/Resources/cli-icons/copilot.png" width="16"> Copilot | 6 | 终端 | 完整 |
| <img src="docs/images/mascots/qoder.gif" width="28"> | <img src="Sources/CodeIsland/Resources/cli-icons/qoder.png" width="16"> Qoder | 10 | IDE | 完整 |
| <img src="docs/images/mascots/factory.gif" width="28"> | <img src="Sources/CodeIsland/Resources/cli-icons/factory.png" width="16"> Factory | 10 | IDE | 完整 |
| <img src="docs/images/mascots/codebuddy.gif" width="28"> | <img src="Sources/CodeIsland/Resources/cli-icons/codebuddy.png" width="16"> CodeBuddy | 10 | APP/终端 | 完整 |
| <img src="docs/images/mascots/opencode.gif" width="28"> | <img src="Sources/CodeIsland/Resources/cli-icons/opencode.png" width="16"> OpenCode | All | APP/终端 | 完整 |

## 安装

### Homebrew（推荐）

```bash
brew tap wxtsky/tap
brew install --cask ai-island
```

### 手动下载

1. 前往 [Releases](https://github.com/wxtsky/CodeIsland/releases) 页面
2. 下载发行版 DMG（上游可能仍命名为 `CodeIsland.dmg`）
3. 打开 DMG，将 **`ai-island.app`** 拖入「应用程序」（升级时请删掉旧版 `.app` 再拖入）
4. 启动应用后会自动为检测到的 AI 工具安装 hooks

> **提示：** 首次启动时 macOS 可能弹出安全提示，前往 **系统设置 → 隐私与安全性** 点击 **仍要打开** 即可。

### 从源码构建

需要 **macOS 14+** 和 **Swift 5.9+**。

```bash
git clone https://github.com/wxtsky/CodeIsland.git
cd CodeIsland

# 开发模式（debug 构建 + 启动）
swift build && open .build/debug/AIIsland.app

# 发布模式（通用二进制：Apple Silicon + Intel）
# 默认同时生成 .app 与 .build/release/ai-island.dmg（系统 hdiutil，无需 create-dmg），DMG 可拷到其他 Mac 安装
./build.sh
open .build/release/ai-island.app
# 或: open .build/release/ai-island.dmg
```

## 工作原理

```
AI 工具 (Claude/Codex/Gemini/Cursor/...)
  → 触发 Hook 事件
    → ai-island-bridge（原生 Swift 二进制，约 86KB）
      → Unix socket → /tmp/ai-island-<uid>.sock
        → AIIsland 接收事件
          → 实时更新 UI
```

本应用在各 AI 工具配置中安装轻量 hooks；事件经 Unix socket 的 JSON 传到应用并更新刘海面板。

**OpenCode** 使用 JS 插件直接连接 socket，无需 bridge 二进制。

## 设置

设置面板共 7 个标签页：

- **通用** — 语言、登录时启动、显示器选择
- **行为** — 自动隐藏、智能抑制、会话清理
- **外观** — 面板高度、字体大小、AI 回复行数
- **角色** — 预览所有像素风角色及动画
- **声音** — 8-bit 风格音效通知
- **Hooks** — 查看 CLI 安装状态、重新安装或卸载 hooks
- **关于** — 版本信息、导出诊断与外链（不向远端检查更新）

> **独立维护：** 应用不会请求 GitHub Release 或应用内自动升级，请通过你自己的构建或分发方式更新。

## 系统要求

- macOS 14.0（Sonoma）或更高版本
- 在带刘海的 MacBook 上效果最佳，也支持外接显示器

## 致谢

本项目受 [@farouqaldori](https://github.com/farouqaldori) 的 [claude-island](https://github.com/farouqaldori/claude-island) 启发，感谢提供了将 AI Agent 状态带入 macOS 刘海的创意。

## Star History

<a href="https://www.star-history.com/?repos=wxtsky%2FCodeIsland&type=date&legend=bottom-right">
 <picture>
   <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/chart?repos=wxtsky/CodeIsland&type=date&theme=dark&legend=top-left" />
   <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/chart?repos=wxtsky/CodeIsland&type=date&legend=top-left" />
   <img alt="Star History Chart" src="https://api.star-history.com/chart?repos=wxtsky/CodeIsland&type=date&legend=top-left" />
 </picture>
</a>

## 许可证

MIT 许可证 — 详见 [LICENSE](LICENSE)。
