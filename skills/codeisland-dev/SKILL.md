---
name: codeisland-dev
description: CodeIsland 项目的开发与调试技能。用于在本仓库执行功能开发、缺陷修复、测试补齐、构建验证、Hook 通信排查、目录定位与代码变更验证。触发场景包括修改 `Sources/` 或 `Tests/` 下 Swift 代码、运行 `swift build`/`swift test`、排查会话事件或面板行为、以及需要按仓库约定执行开发工作流时。
---

# CodeIsland Dev

## 概览

在 CodeIsland 仓库内执行标准化开发循环：先定位影响面，再最小化修改，最后用构建与测试验证结果。
优先使用仓库现有命令和目录约定，避免引入额外工具链复杂度。

## 工作流

1. 确认改动范围
- 优先阅读 `Package.swift`、目标模块对应源码和关联测试。
- 只修改与需求直接相关的文件，避免顺手重构。

2. 快速建立上下文
- 代码入口优先看：`Sources/CodeIsland/CodeIslandApp.swift`、`Sources/CodeIsland/AppState.swift`、`Sources/CodeIsland/HookServer.swift`。
- Core 逻辑优先看：`Sources/CodeIslandCore/`。
- 测试优先在对应 target 下补齐：`Tests/CodeIslandTests/`、`Tests/CodeIslandCoreTests/`。

3. 实施改动
- 保持 Swift 风格与现有命名一致。
- 针对行为变更同步补充或更新测试。
- 不修改与任务无关的资源和脚本。

4. 验证
- 至少运行受影响范围对应的构建或测试。
- 若是跨模块改动，运行完整 `swift test`。
- 若涉及 UI 运行行为，补充手动验证步骤说明。

5. 结果汇报
- 明确列出改动文件、验证命令、未执行项与原因。
- 若存在残留风险，标注下一步建议。

## 决策规则

- 仅 Core 层变更：优先运行 `swift test --filter CodeIslandCoreTests`。
- 仅 App 层变更：优先运行 `swift test --filter CodeIslandTests`。
- 事件解析/会话标题相关：同时覆盖 `CodeIslandCoreTests` 与 `CodeIslandTests`。
- 涉及构建脚本或打包行为：切换到 `$codeisland-release` 技能处理。

## 参考资料

按需读取以下文件，不要一次性加载全部内容：
- `references/dev-commands.md`：常用开发/测试/调试命令。
- `references/code-map.md`：主要目录与组件职责速查。
