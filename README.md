<h1 align="center">
  <img src="logo.svg" width="48" height="48" alt="AI Dynamic Island logo (pixel dragon)" valign="middle">&nbsp;
  AI Dynamic Island · AI灵动岛
</h1>
<p align="center">
  <b>Real-time AI coding agent status in your MacBook notch (AIIsland / ai-island)</b><br>
  <a href="#installation">Install</a> •
  <a href="#features">Features</a> •
  <a href="#supported-tools">Supported Tools</a> •
  <a href="#build-from-source">Build</a><br>
  English | <a href="README.zh-CN.md">简体中文</a>
</p>

---

<p align="center">
  <img src="docs/images/notch-panel.png" width="700" alt="AI灵动岛 panel preview">
</p>

## What is this app?

**AI灵动岛** (English UI: **AI Dynamic Island**) is the display name. The Swift package is **AIIsland**; persistence lives under **`~/.ai-island`**, the Unix socket is **`/tmp/ai-island-<uid>.sock`**, and CLI hooks use **`~/.claude/hooks/ai-island-hook.sh`** plus **`ai-island-bridge`**. Override the socket with env **`AI_ISLAND_SOCKET_PATH`** if needed.

It connects to **9 AI coding tools** via Unix socket IPC, displaying session status, tool calls, permission requests, and more — in a compact, pixel-art styled panel (including an optional green pixel dragon mascot).

## Features

- **Notch-native UI** — Expands from the MacBook notch, collapses when idle, with glassmorphism design and ambient particle effects
- **Compact bar status** — When collapsed: pixel mascot plus localized status text and optional preview; no SF Symbol beside the label (keeps the notch bar uncluttered)
- **Smooth motion** — Spring open/close, blur transitions, and lightweight indicators tuned to stay smooth on the menu-bar panel (heavy always-on effects disabled for performance)
- **9 AI tools supported** — Claude Code, Codex, Gemini CLI, Cursor, Copilot, Qoder, Factory, CodeBuddy, OpenCode
- **Live status tracking** — See active sessions, tool calls, and AI responses in real time
- **Permission management** — Approve/deny tool permissions directly from the panel
- **Pending interaction visibility** — When approval, Q&A, or plan review is open, the panel uses the same open animation as other cards, stays on-screen even if you use “hide in fullscreen” or “hide when no session”, is brought to the front, and is not dismissed by an outside click (including plan review)
- **Question answering** — Respond to agent questions without leaving your current app
- **Pixel-art mascots** — Each AI tool has its own animated character; optional **Pyro** (green pixel dragon) with per-state motion, or a **custom image** (PNG/JPEG/WebP, or **animated GIF**) via Settings → Mascots (small pixel assets stay sharp when scaled). **Mascot speed** applies to the **menu-bar** mascot (full `TimelineView` animation). **Session list cards** use a **frozen representative pose** per status (no per-card timers, no whole-list refresh) so many sessions stay cheap; status changes still update the pose immediately.
- **One-click jump** — Click a session to jump to its terminal tab or IDE window
- **Smart suppress** — Tab-level terminal detection: only suppresses notifications when you're looking at the specific session tab, not just the terminal app
- **Sound effects** — Optional 8-bit sound notifications for session events
- **Per-tool Hooks** — Each CLI is **off by default**; turn one on to install hooks, discover sessions under its path, and watch that root. Optional custom data directory (otherwise the app shows and uses the default path). **Off** = no file watching for that tool.
- **Bilingual UI** — English and Chinese, auto-detects system language
- **Multi-display** — Works with external monitors, auto-detects notch displays

## Supported Tools

| | Tool | Events | Jump | Status |
|:---:|------|--------|------|--------|
| <img src="docs/images/mascots/claude.gif" width="28"> | <img src="Sources/CodeIsland/Resources/cli-icons/claude.png" width="16"> Claude Code | 13 | Terminal tab | Full |
| <img src="docs/images/mascots/codex.gif" width="28"> | <img src="Sources/CodeIsland/Resources/cli-icons/codex.png" width="16"> Codex | 3 | Terminal | Basic |
| <img src="docs/images/mascots/gemini.gif" width="28"> | <img src="Sources/CodeIsland/Resources/cli-icons/gemini.png" width="16"> Gemini CLI | 6 | Terminal | Full |
| <img src="docs/images/mascots/cursor.gif" width="28"> | <img src="Sources/CodeIsland/Resources/cli-icons/cursor.png" width="16"> Cursor | 10 | IDE | Full |
| <img src="docs/images/mascots/copilot.gif" width="28"> | <img src="Sources/CodeIsland/Resources/cli-icons/copilot.png" width="16"> Copilot | 6 | Terminal | Full |
| <img src="docs/images/mascots/qoder.gif" width="28"> | <img src="Sources/CodeIsland/Resources/cli-icons/qoder.png" width="16"> Qoder | 10 | IDE | Full |
| <img src="docs/images/mascots/factory.gif" width="28"> | <img src="Sources/CodeIsland/Resources/cli-icons/factory.png" width="16"> Factory | 10 | IDE | Full |
| <img src="docs/images/mascots/codebuddy.gif" width="28"> | <img src="Sources/CodeIsland/Resources/cli-icons/codebuddy.png" width="16"> CodeBuddy | 10 | APP/Terminal | Full |
| <img src="docs/images/mascots/opencode.gif" width="28"> | <img src="Sources/CodeIsland/Resources/cli-icons/opencode.png" width="16"> OpenCode | All | APP/Terminal | Full |

## Installation

### Gitee Release (recommended: DMG)

1. Open [Gitee Releases](https://gitee.com/duyanqi/aI-island/releases) and download the latest **`ai-island.dmg`** (produced by `./build.sh`).
2. Open the DMG and drag **`ai-island.app`** into Applications (remove older copies when upgrading).
3. If Gatekeeper blocks the app: **System Settings → Privacy & Security → Open Anyway**.

**Download the latest DMG via script** (requires at least one Release that includes a `.dmg`; review the script before running):

```bash
curl -fsSL https://gitee.com/duyanqi/aI-island/raw/master/scripts/install-latest-dmg-from-gitee.sh | bash
```

If your default branch is **`main`**, replace **`master`** with **`main`** in the URL. Saves to `~/Downloads` by default and opens the disk image. For a **private** repo, set **`GITEE_ACCESS_TOKEN`**.

### Homebrew (optional)

Install from the Cask in this repo (the matching **`ai-island.dmg`** must exist on Gitee for that version tag):

```bash
brew install --cask https://gitee.com/duyanqi/aI-island/raw/master/packaging/homebrew/ai-island.rb
```

After each release, update **`version`** in `packaging/homebrew/ai-island.rb` and set **`sha256`** from `shasum -a 256 ai-island.dmg` (replace `sha256 :no_check` when possible).

### Build from Source

Requires **macOS 14+** and **Swift 5.9+**.

```bash
git clone https://gitee.com/duyanqi/aI-island.git
cd CodeIsland

# Development (debug build + launch)
swift build && open .build/debug/AIIsland.app

# Release (universal binary: Apple Silicon + Intel)
./build.sh
open .build/release/ai-island.app
```

### Maintainers: publishing on Gitee

1. Bump the version in **`Info.plist`**.
2. Run **`./build.sh`** → **`.build/release/ai-island.dmg`**.
3. Create a Gitee **Release** with tag **`v` + version** (e.g. `v1.0.17`) and attach **`ai-island.dmg`** (same filename as in the Homebrew `url`).
4. If you ship the Homebrew Cask, update **`packaging/homebrew/ai-island.rb`** **`version`** and **`sha256`**.

---

## Development Guide

### Prerequisites

| Tool | Version | Check Command |
|------|---------|---------------|
| macOS | 14.0 (Sonoma)+ | `sw_vers` |
| Xcode | 15.0+ | `xcodebuild -version` |
| Swift | 5.9+ | `swift --version` |
| Xcode Command Line Tools | Latest | `xcode-select -p` |

```bash
# Install Xcode Command Line Tools (if not installed)
xcode-select --install
```

### Project Structure

```
AIIsland/ (repo folder may still be named CodeIsland on disk)
├── Package.swift                    # SPM package `AIIsland` (swift-tools-version: 5.9)
├── Info.plist                       # App bundle metadata (version, permissions)
├── AIIsland.entitlements            # App sandbox entitlements (AppleEvents)
├── build.sh                         # Release build script (universal binary + signing)
├── Assets.xcassets/                 # App icon assets
├── AppIcon.icon/                    # App icon source
├── Sources/
│   ├── CodeIsland/                  # Main app sources (SPM target `AIIsland`)
│   │   ├── AIIslandApp.swift        # App entry point (@main)
│   │   ├── AppDelegate.swift        # NSApplicationDelegate lifecycle
│   │   ├── AppState.swift           # Centralized state management (@Observable)
│   │   ├── HookServer.swift         # Unix socket server for hook events
│   │   ├── ConfigInstaller.swift    # Auto-install hooks to AI tools
│   │   ├── NotchPanelView.swift     # Main notch panel SwiftUI view
│   │   ├── PanelWindowController.swift  # NSPanel window management
│   │   ├── ScreenDetector.swift     # Display/notch detection
│   │   ├── TerminalActivator.swift  # Terminal tab-level jump (AppleScript)
│   │   ├── SoundManager.swift       # 8-bit sound effects
│   │   ├── Settings.swift           # Settings keys and defaults
│   │   ├── SettingsView.swift       # Settings UI (7 tabs)
│   │   ├── Models.swift             # Data models (HookEvent, Session, etc.)
│   │   ├── IslandSurface.swift      # Panel state enum
│   │   ├── NotchAnimation.swift     # Animations + design tokens
│   │   ├── L10n.swift               # i18n (English/Chinese)
│   │   ├── *View.swift              # Pixel mascot views (Claude, Codex, Gemini...)
│   │   └── Resources/              # Bundled assets (sounds, icons, JS plugin)
│   ├── CodeIslandCore/              # Shared core library (target `AIIslandCore`)
│   │   ├── Models.swift             # Shared data models
│   │   ├── EventNormalizer.swift    # Hook event parsing
│   │   ├── SessionSnapshot.swift    # Session state snapshots
│   │   ├── ChatMessageTextFormatter.swift  # Message formatting
│   │   └── SocketPath.swift         # Unix socket path resolution
│   └── CodeIslandBridge/            # CLI bridge binary `ai-island-bridge` (~86KB)
│       └── main.swift               # Bridge entry point
└── Tests/
    ├── CodeIslandCoreTests/         # Core library tests
    └── CodeIslandTests/             # App logic tests
```

### Using Xcode

#### Open in Xcode

```bash
# Method 1: Open Package.swift directly (recommended)
open Package.swift

# Method 2: Generate Xcode project (optional, rarely needed)
swift package generate-xcodeproj
open CodeIsland.xcodeproj
```

> **Tip:** Opening `Package.swift` directly uses Xcode's native SPM integration, which is simpler and recommended.

#### Xcode Scheme Setup

After opening in Xcode:

1. **Select Scheme** — Choose `AIIsland` from the scheme selector (top-left dropdown)
2. **Select Target** — Ensure "My Mac" is selected as the run destination
3. **Build Settings** — Xcode reads from `Package.swift`, no manual configuration needed

Available schemes:
- `AIIsland` — Main app (run this for development)
- `ai-island-bridge` — CLI bridge binary
- `AIIslandCore` — Core shared library

#### Run & Debug in Xcode

| Action | Shortcut | Description |
|--------|----------|-------------|
| Build | `⌘B` | Compile without running |
| Run | `⌘R` | Build and launch the app |
| Stop | `⌘.` | Stop running app |
| Clean Build | `⇧⌘K` | Clean derived data |
| Debug Console | `⇧⌘C` | Show debug output |

**Debug Tips:**
- Set breakpoints by clicking the line number gutter
- Use `⌘⇧O` to quick-open any file
- The app runs as an "agent" (`LSUIElement = true`), so it only appears in the menu bar, not the Dock
- Check `Console.app` or Xcode's debug console for log output

#### Xcode Build Configuration

| Config | Use Case | Optimization |
|--------|----------|-------------|
| Debug | Daily development | None (`-Onone`), includes debug symbols |
| Release | Testing/distribution | Full (`-O`), stripped symbols |

### Command-Line Development

#### Build

```bash
# Debug build (fast, for development)
swift build

# Release build (optimized, single architecture)
swift build -c release

# Build specific target
swift build --target AIIslandCore
swift build --target ai-island-bridge
```

#### Run

```bash
# Run debug build directly
swift run AIIsland

# Or build first, then launch the .app bundle
swift build
open .build/debug/AIIsland.app

# Kill existing instance before re-launching
pkill -x AIIsland; swift build && open .build/debug/AIIsland.app
```

#### Test

```bash
# Run all tests
swift test

# Run specific test target
swift test --filter AIIslandCoreTests
swift test --filter AIIslandTests

# Run a single test case
swift test --filter ChatMessageTextFormatterTests
swift test --filter SessionSnapshotTitleTests

# Run tests with verbose output
swift test -v
```

Test files:
- `Tests/CodeIslandCoreTests/` — target `AIIslandCoreTests`
- `Tests/CodeIslandTests/` — target `AIIslandTests`

### Release Build & Packaging

#### Full Release Build

```bash
# Standard release build: universal .app + compressed DMG (no extra tools — uses hdiutil)
./build.sh

# Output:
#   .build/release/ai-island.app
#   .build/release/ai-island.dmg   # 内含 .app 与「应用程序」替身，可拷到另一台 Mac 双击安装

# 只要 .app、不要 DMG：
./build.sh --no-dmg
```

`build.sh` does the following:
1. Builds for both `arm64` and `x86_64` architectures
2. Creates universal binary via `lipo`
3. Assembles `.app` bundle (MacOS binary + Helpers + Resources)
4. Compiles app icon from `Assets.xcassets`
5. Copies SPM resource bundles
6. Code signs with Developer ID (or ad-hoc if no certificate found)
7. Unless `--no-dmg`: builds **`ai-island.dmg`** with `hdiutil` (UDZO), staging includes an **Applications** symlink for drag-to-install

#### Notarization & DMG Distribution

```bash
# First, store Apple credentials in Keychain (one-time setup):
xcrun notarytool store-credentials "AIIsland" \
  --apple-id "your@apple.id" \
  --team-id "YOURTEAMID" \
  --password "app-specific-password"

# Build + notarize app + DMG (requires Developer ID signing identity on this Mac)
./build.sh --notarize
```

With `--notarize` and a **Developer ID** identity:
1. Submits the app (ZIP) to Apple, staples the app when accepted
2. Builds the DMG from the stapled app, signs the DMG, submits and staples the DMG

Ad-hoc builds still get a DMG for copying to another Mac; Gatekeeper may prompt until the user approves in **System Settings → Privacy & Security** (unless you use Developer ID + notarization).

#### Manual Install

```bash
# Build and install to /Applications
./build.sh
cp -R .build/release/ai-island.app /Applications/ai-island.app

# Launch
open /Applications/ai-island.app
```

### Code Signing

| Scenario | Signing Identity | How |
|----------|-----------------|-----|
| Local dev | Ad-hoc (`-`) | Auto-detected if no certificate |
| Team internal | Apple Development | Via Xcode or `security find-identity` |
| Public distribution | Developer ID Application | Set `SIGN_ID` env var or auto-detected |

```bash
# Check available signing identities
security find-identity -v -p codesigning

# Override signing identity
SIGN_ID="Developer ID Application: Your Name (TEAMID)" ./build.sh
```

### Entitlements

The app uses minimal entitlements defined in `AIIsland.entitlements`:

| Entitlement | Purpose |
|-------------|---------|
| `com.apple.security.automation.apple-events` | Send AppleScript to terminal apps for tab-level jumping |

macOS will prompt the user for Automation permission on first use.

### Debugging Hook Communication

```bash
# Check if the Unix socket is active
ls -la /tmp/ai-island-$(id -u).sock

# Send a test event manually
echo '{"type":"SessionStart","sessionId":"test-123","source":"claude","cwd":"/tmp"}' | \
  nc -U /tmp/ai-island-$(id -u).sock

# Check hook installation for Claude
cat ~/.claude/hooks.json

# View bridge binary path
ls -la ~/.claude/hooks/ai-island-bridge
```

### Common Issues

| Problem | Solution |
|---------|----------|
| App doesn't appear | It's a menu bar agent — look for the icon in the menu bar, not the Dock |
| "Cannot be opened" warning | System Settings → Privacy & Security → Open Anyway |
| Hooks not working | Settings → Hooks: turn the tool **on**, then Reinstall; or restart the AI tool |
| No sessions for a tool | Enable that tool’s toggle on Hooks; if data lives elsewhere, set a custom directory |
| High CPU in Activity Monitor | Lower **Mascot speed**; list mascots are static poses (animated bar only). Custom **GIF** mascots still decode in the list |
| No notch panel | Ensure running on a MacBook with notch, or check Settings → General → Display |
| Build fails on Xcode 14 | Requires Xcode 15+ (Swift 5.9) |
| `swift build` fails | Run `xcode-select --install` and ensure Xcode CLT is current |

### Development Workflow Summary

```
1. Edit code    →  Xcode (⌘B to check, ⌘R to run)
                   or: swift build && open .build/debug/AIIsland.app

2. Run tests    →  Xcode (⌘U)
                   or: swift test

3. Release      →  ./build.sh
                   → cp -R .build/release/ai-island.app /Applications/

4. Distribute   →  ./build.sh --notarize
                   → Upload .build/release/ai-island.dmg
```

---

## How It Works

```
AI Tool (Claude/Codex/Gemini/Cursor/Copilot/...)
  → Hook event triggered
    → ai-island-bridge (native Swift binary, ~86KB)
      → Unix socket → /tmp/ai-island-<uid>.sock
        → AIIsland app receives event
          → Updates UI in real time
```

The app installs lightweight hooks into each AI tool's config. When the tool triggers an event (session start, tool call, permission request, etc.), the hook sends JSON through the Unix socket. The app listens and updates the notch panel instantly.

For **OpenCode**, a JS plugin connects directly to the socket — no bridge binary needed.

## Settings

The app provides a 7-tab settings panel:

- **General** — Language, launch at login, display selection
- **Behavior** — Auto-hide, smart suppress, session cleanup
- **Appearance** — Panel height, font size, AI reply lines
- **Mascots** — Preview all pixel-art characters and their animations
- **Sound** — 8-bit sound effects for session events
- **Hooks** — Per-tool on/off (default off), optional custom session directory, reinstall/uninstall; only enabled tools are watched for discovery
- **About** — Version info, export diagnostics, and links (no remote update checks)

> **Forks / independent builds:** The app does not query GitHub for new releases or auto-install updates. Upgrade via your own build or distribution channel.

## Requirements

- macOS 14.0 (Sonoma) or later
- Works best on MacBooks with a notch, but also works on external displays

## Acknowledgments

This project was inspired by [claude-island](https://github.com/farouqaldori/claude-island) by [@farouqaldori](https://github.com/farouqaldori). Thanks for the original idea of bringing AI agent status into the macOS notch.

## Star

If you find it useful, star the [Gitee repository](https://gitee.com/duyanqi/aI-island).

## License

MIT License — see [LICENSE](LICENSE) for details.
