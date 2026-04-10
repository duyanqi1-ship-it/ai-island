# CodeIsland 发布命令速查

## 标准发布构建

```bash
./build.sh
open .build/release/ai-island.app
```

## 覆盖签名身份

```bash
SIGN_ID="Developer ID Application: Your Name (TEAMID)" ./build.sh
```

## 公证与 DMG

```bash
# 一次性：保存 notarytool 凭据到钥匙串
xcrun notarytool store-credentials "AIIsland" \
  --apple-id "your@apple.id" \
  --team-id "TEAMID" \
  --password "app-specific-password"

# 构建 + 公证 + DMG
./build.sh --notarize
```

## 使用 scripts/build-dmg.sh（备用流程）

```bash
./scripts/build-dmg.sh 1.0.7
```

## 提取某版本变更日志

```bash
./scripts/extract-changelog.sh 1.0.6
./scripts/extract-changelog.sh v1.0.6
```
