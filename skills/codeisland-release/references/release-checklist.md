# CodeIsland 发布检查清单

## 1. 版本一致性

- `Info.plist` 的 `CFBundleShortVersionString` 与目标版本一致。
- `CHANGELOG.md` 包含对应版本段落（如 `## [v1.0.6]`）。

## 2. 构建与签名

- 运行 `./build.sh` 成功。
- 产物存在：`.build/release/ai-island.app`。
- 签名检查：

```bash
codesign -dv --verbose=4 .build/release/ai-island.app
```

## 3. 公证（可选但推荐用于分发）

- 已配置 notary profile：`xcrun notarytool store-credentials`。
- 运行 `./build.sh --notarize` 成功。
- 若失败，查看 notary log 并修复后重试。

## 4. DMG 产物

- 存在 `.build/release/ai-island.dmg`（默认 `./build.sh` 即生成；`--notarize` 时再公证装订 DMG）。
- DMG 可挂载并包含正确 `.app`。

## 5. 基础冒烟

- 应用可启动。
- 面板可展示。
- 至少一类 AI 工具事件可被接收。

## 6. 发布材料

- 提取 changelog 对应版本文案。
- 确认上传产物文件名与说明一致。

## 7. Gitee Release（本仓库分发）

- 在 Gitee **发行版** 新建 Release：标签 **`v` + 版本号**（与 `Info.plist` 一致，如 `v1.0.17`）。
- 上传附件 **`ai-island.dmg`**（与 `./build.sh` 产物同名）。
- 若使用 Homebrew Cask：更新 `packaging/homebrew/ai-island.rb` 的 **`version`**，并写入 **`sha256`**（`shasum -a 256 ai-island.dmg`）。
- 推送后，用户可用 `scripts/install-latest-dmg-from-gitee.sh` 拉取最新 DMG。
