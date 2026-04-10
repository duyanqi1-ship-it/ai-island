---
name: codeisland-release
description: CodeIsland 项目的发布与分发技能。用于执行通用二进制构建、代码签名、公证、DMG 打包、版本校对与发布前检查。触发场景包括运行 `./build.sh`、`./build.sh --notarize`、处理 `scripts/build-dmg.sh` 或 `scripts/extract-changelog.sh`、准备 GitHub Releases 产物与发布说明时。
---

# CodeIsland Release

## 概览

在 CodeIsland 仓库内执行可复现的发布流程，确保产物一致、签名状态清晰、分发文件完整。
优先使用仓库已有 `build.sh` 与 `scripts/`，避免重复造轮子。

## 发布工作流

1. 发布前检查
- 确认版本号来源（`Info.plist`、`CHANGELOG.md`）。
- 确认本地工具可用：`swift`、`xcrun`、`codesign`；`build.sh` 默认用系统 `hdiutil` 生成 DMG，无需 `create-dmg`。

2. 构建产物
- 标准发布构建：运行 `./build.sh`，产出 `.build/release/ai-island.app` 与 `.build/release/ai-island.dmg`（`--no-dmg` 可跳过磁盘映像）。
- 若要发版分发：按需运行 `./build.sh --notarize`。

3. 签名与公证
- 若本机存在 `Developer ID Application` 证书，脚本会优先使用。
- 未配置证书时允许 ad-hoc 签名，仅用于本地验证，不用于公开分发。
- 公证依赖 `notarytool` keychain profile（默认 `AIIsland`，需先用 `store-credentials` 创建）。

4. DMG 与发布说明
- 公证流程通过后验证 `.dmg` 是否生成并可挂载。
- 从 `CHANGELOG.md` 提取目标版本说明，作为 Release Notes。

5. 发布回归
- 至少完成一次应用启动与基础功能冒烟检查（面板可打开、事件可接收）。
- 记录未完成检查项与风险。

## 规则

- 涉及发布脚本改动时，必须说明对签名、公证、DMG 的影响。
- 不在未知证书状态下承诺“可直接分发”。
- 若用户只做开发验证，不默认执行公证与 DMG 打包。

## 参考资料

按需读取以下文件：
- `references/release-checklist.md`：发布检查清单。
- `references/release-commands.md`：构建/公证/打包命令示例。
