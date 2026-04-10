# CodeIsland 代码地图

## 关键目标

- `CodeIsland`：主应用（UI、状态、Hook 服务、设置）。
- `CodeIslandCore`：共享核心逻辑（模型、事件归一化、快照、socket 路径）。
- `codeisland-bridge`：桥接可执行文件。

## 关键目录

- `Sources/CodeIsland/`
  - `CodeIslandApp.swift`：应用入口。
  - `AppState.swift`：核心状态容器。
  - `HookServer.swift`：IPC 事件入口。
  - `PanelWindowController.swift`、`NotchPanelView.swift`：面板与展示逻辑。
  - `ConfigInstaller.swift`：各 AI 工具 Hook 配置安装。
- `Sources/CodeIslandCore/`
  - `EventNormalizer.swift`：事件解析与规范化。
  - `SessionSnapshot.swift`：会话状态聚合。
  - `ChatMessageTextFormatter.swift`：文本显示格式化。
- `Tests/CodeIslandTests/`：App 逻辑测试。
- `Tests/CodeIslandCoreTests/`：Core 逻辑测试。

## 常见改动映射

- 会话状态显示异常：优先检查 `HookServer.swift`、`AppState.swift`、`SessionSnapshot.swift`。
- 标题/消息文案异常：优先检查 `ChatMessageTextFormatter.swift` 与对应测试。
- 工具识别或图标问题：优先检查 `Resources/cli-icons/` 与来源映射逻辑。
- 终端跳转异常：优先检查 `TerminalActivator.swift`、`ScreenDetector.swift`。
