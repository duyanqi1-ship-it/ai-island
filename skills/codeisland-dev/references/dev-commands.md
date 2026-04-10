# CodeIsland 开发命令速查

## 构建

```bash
# Debug 构建
swift build

# Release 构建（单架构）
swift build -c release

# 构建单个 target
swift build --target CodeIslandCore
swift build --target codeisland-bridge
```

## 运行

```bash
# 直接运行可执行文件
swift run CodeIsland

# 先构建再打开 App Bundle
swift build
open .build/debug/CodeIsland.app

# 先杀进程再重启
pkill -x CodeIsland; swift build && open .build/debug/CodeIsland.app
```

## 测试

```bash
# 全量测试
swift test

# 按测试目标运行
swift test --filter CodeIslandCoreTests
swift test --filter CodeIslandTests

# 按测试类运行
swift test --filter ChatMessageTextFormatterTests
swift test --filter SessionSnapshotTitleTests

# 详细输出
swift test -v
```

## Hook 通信排查

```bash
# 查看 Unix socket
ls -l /tmp/codeisland.sock

# 手动发送测试事件
echo '{"type":"SessionStart","sessionId":"test-123","source":"claude","cwd":"/tmp"}' | nc -U /tmp/codeisland.sock
```

## 环境检查

```bash
swift --version
xcodebuild -version
xcode-select -p
sw_vers
```
