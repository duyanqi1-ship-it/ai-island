<h1 align="center">
  <img src="logo.svg" width="48" height="48" alt="AI Dynamic Island logo (pixel dragon)" valign="middle">&nbsp;
  AI Dynamic Island · AI灵动岛
</h1>
<p align="center">
  <b>Real-time AI coding agent status in your MacBook notch — fork of the open-source CodeIsland project</b><br>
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

**AI灵动岛** (shown in English as **AI Dynamic Island**) is the user-facing name of this fork. It lives in your MacBook's notch and shows what your AI coding agents are doing in real time. Internally the Swift package and Unix socket paths still use the **CodeIsland** name so existing hooks and `~/.codeisland` data stay compatible.

It connects to **9 AI coding tools** via Unix socket IPC, displaying session status, tool calls, permission requests, and more — in a compact, pixel-art styled panel (including an optional green pixel dragon mascot).

## Features

- **Notch-native UI** — Expands from the MacBook notch, collapses when idle, with glassmorphism design and ambient particle effects
- **Compact bar status** — When collapsed: pixel mascot plus localized status text and optional preview; no SF Symbol beside the label (keeps the notch bar uncluttered)
- **Smooth motion** — Spring open/close, blur transitions, and lightweight indicators tuned to stay smooth on the menu-bar panel (heavy always-on effects disabled for performance)
- **9 AI tools supported** — Claude Code, Codex, Gemini CLI, Cursor, Copilot, Qoder, Factory, CodeBuddy, OpenCode
- **Live status tracking** — See active sessions, tool calls, and AI responses in real time
- **Permission management** — Approve/deny tool permissions directly from the panel
- **Question answering** — Respond to agent questions without leaving your current app
- **Pixel-art mascots** — Each AI tool has its own animated character; optional **Pyro** (green pixel dragon) with per-state motion, or a **custom image** (PNG/JPEG/WebP, or **animated GIF**) via Settings → Mascots (small pixel assets stay sharp when scaled)
- **One-click jump** — Click a session to jump to its terminal tab or IDE window
- **Smart suppress** — Tab-level terminal detection: only suppresses notifications when you're looking at the specific session tab, not just the terminal app
- **Sound effects** — Optional 8-bit sound notifications for session events
- **Auto hook install** — Automatically configures hooks for all detected CLI tools, with auto-repair and version tracking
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

### Homebrew (Recommended)

```bash
brew tap wxtsky/tap
brew install --cask codeisland
```

### Manual Download

1. Go to [Releases](https://github.com/wxtsky/CodeIsland/releases)
2. Download the release DMG (upstream may be named `CodeIsland.dmg`)
3. Open the DMG and drag the `.app` into Applications (this repo’s `./build.sh` produces **`AI灵动岛.app`**)
4. Launch the app — it will automatically install hooks for all detected AI tools

> **Note:** On first launch, macOS may show a security warning. Go to **System Settings → Privacy & Security** and click **Open Anyway**.

### Build from Source

Requires **macOS 14+** and **Swift 5.9+**.

```bash
git clone https://github.com/wxtsky/CodeIsland.git
cd CodeIsland

# Development (debug build + launch)
swift build && open .build/debug/CodeIsland.app

# Release (universal binary: Apple Silicon + Intel)
./build.sh
open .build/release/AI灵动岛.app
```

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
CodeIsland/
├── Package.swift                    # SPM package definition (swift-tools-version: 5.9)
├── Info.plist                       # App bundle metadata (version, permissions)
├── CodeIsland.entitlements          # App sandbox entitlements (AppleEvents)
├── build.sh                         # Release build script (universal binary + signing)
├── Assets.xcassets/                 # App icon assets
├── AppIcon.icon/                    # App icon source
├── Sources/
│   ├── CodeIsland/                  # Main app target (37 Swift files)
│   │   ├── CodeIslandApp.swift      # App entry point (@main)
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
│   ├── CodeIslandCore/              # Shared core library
│   │   ├── Models.swift             # Shared data models
│   │   ├── EventNormalizer.swift    # Hook event parsing
│   │   ├── SessionSnapshot.swift    # Session state snapshots
│   │   ├── ChatMessageTextFormatter.swift  # Message formatting
│   │   └── SocketPath.swift         # Unix socket path resolution
│   └── CodeIslandBridge/            # CLI bridge binary (~86KB)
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

1. **Select Scheme** — Choose `CodeIsland` from the scheme selector (top-left dropdown)
2. **Select Target** — Ensure "My Mac" is selected as the run destination
3. **Build Settings** — Xcode reads from `Package.swift`, no manual configuration needed

Available schemes:
- `CodeIsland` — Main app (run this for development)
- `codeisland-bridge` — CLI bridge binary
- `CodeIslandCore` — Core shared library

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
swift build --target CodeIslandCore
swift build --target codeisland-bridge
```

#### Run

```bash
# Run debug build directly
swift run CodeIsland

# Or build first, then launch the .app bundle
swift build
open .build/debug/CodeIsland.app

# Kill existing instance before re-launching
pkill -x CodeIsland; swift build && open .build/debug/CodeIsland.app
```

#### Test

```bash
# Run all tests
swift test

# Run specific test target
swift test --filter CodeIslandCoreTests
swift test --filter CodeIslandTests

# Run a single test case
swift test --filter ChatMessageTextFormatterTests
swift test --filter SessionSnapshotTitleTests

# Run tests with verbose output
swift test -v
```

Test files:
- `Tests/CodeIslandCoreTests/` — `ChatMessageTextFormatterTests`, `DerivedSessionStateTests`, `SessionSnapshotTitleTests`
- `Tests/CodeIslandTests/` — `AppStateCodexTranscriptTests`, `ConfigInstallerTests`, `PanelWindowControllerTests`, `ScreenDetectorTests`, `SessionPersistenceTests`, `SessionTitleStoreTests`

### Release Build & Packaging

#### Full Release Build

```bash
# Standard release build (universal binary: ARM64 + x86_64, code signed)
./build.sh

# Output: .build/release/CodeIsland.app
```

`build.sh` does the following:
1. Builds for both `arm64` and `x86_64` architectures
2. Creates universal binary via `lipo`
3. Assembles `.app` bundle (MacOS binary + Helpers + Resources)
4. Compiles app icon from `Assets.xcassets`
5. Copies SPM resource bundles
6. Code signs with Developer ID (or ad-hoc if no certificate found)

#### Notarization & DMG Distribution

```bash
# First, store Apple credentials in Keychain (one-time setup):
xcrun notarytool store-credentials "CodeIsland" \
  --apple-id "your@apple.id" \
  --team-id "YOURTEAMID" \
  --password "app-specific-password"

# Build + Notarize + Create DMG
./build.sh --notarize
```

This additionally:
1. Creates a ZIP and submits to Apple for notarization
2. Waits for Apple's approval, then staples the ticket
3. Creates a DMG with drag-to-Applications layout (requires `create-dmg`)
4. Signs and notarizes the DMG as well

```bash
# Install create-dmg if needed
brew install create-dmg
```

#### Manual Install

```bash
# Build and install to /Applications
./build.sh
cp -R .build/release/CodeIsland.app /Applications/CodeIsland.app

# Launch
open /Applications/CodeIsland.app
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

The app uses minimal entitlements defined in `CodeIsland.entitlements`:

| Entitlement | Purpose |
|-------------|---------|
| `com.apple.security.automation.apple-events` | Send AppleScript to terminal apps for tab-level jumping |

macOS will prompt the user for Automation permission on first use.

### Debugging Hook Communication

```bash
# Check if the Unix socket is active
ls -la /tmp/codeisland-$(id -u).sock

# Send a test event manually
echo '{"type":"SessionStart","sessionId":"test-123","source":"claude","cwd":"/tmp"}' | \
  nc -U /tmp/codeisland-$(id -u).sock

# Check hook installation for Claude
cat ~/.claude/hooks.json

# View bridge binary path
ls -la ~/.claude/hooks/codeisland-bridge
```

### Common Issues

| Problem | Solution |
|---------|----------|
| App doesn't appear | It's a menu bar agent — look for the icon in the menu bar, not the Dock |
| "Cannot be opened" warning | System Settings → Privacy & Security → Open Anyway |
| Hooks not working | Settings → Hooks tab → Reinstall, or restart the AI tool |
| No notch panel | Ensure running on a MacBook with notch, or check Settings → General → Display |
| Build fails on Xcode 14 | Requires Xcode 15+ (Swift 5.9) |
| `swift build` fails | Run `xcode-select --install` and ensure Xcode CLT is current |

### Development Workflow Summary

```
1. Edit code    →  Xcode (⌘B to check, ⌘R to run)
                   or: swift build && open .build/debug/CodeIsland.app

2. Run tests    →  Xcode (⌘U)
                   or: swift test

3. Release      →  ./build.sh
                   → cp -R .build/release/CodeIsland.app /Applications/

4. Distribute   →  ./build.sh --notarize
                   → Upload .build/release/CodeIsland.dmg
```

---

## How It Works

```
AI Tool (Claude/Codex/Gemini/Cursor/Copilot/...)
  → Hook event triggered
    → codeisland-bridge (native Swift binary, ~86KB)
      → Unix socket → /tmp/codeisland-<uid>.sock
        → CodeIsland app receives event
          → Updates UI in real time
```

CodeIsland installs lightweight hooks into each AI tool's config. When the tool triggers an event (session start, tool call, permission request, etc.), the hook sends a JSON message through a Unix socket. CodeIsland listens on this socket and updates the notch panel instantly.

For **OpenCode**, a JS plugin connects directly to the socket — no bridge binary needed.

## Settings

CodeIsland provides a 7-tab settings panel:

- **General** — Language, launch at login, display selection
- **Behavior** — Auto-hide, smart suppress, session cleanup
- **Appearance** — Panel height, font size, AI reply lines
- **Mascots** — Preview all pixel-art characters and their animations
- **Sound** — 8-bit sound effects for session events
- **Hooks** — View CLI installation status, reinstall or uninstall hooks
- **About** — Version info and links

## Requirements

- macOS 14.0 (Sonoma) or later
- Works best on MacBooks with a notch, but also works on external displays

## Acknowledgments

This project was inspired by [claude-island](https://github.com/farouqaldori/claude-island) by [@farouqaldori](https://github.com/farouqaldori). Thanks for the original idea of bringing AI agent status into the macOS notch.

## Star History

<a href="https://www.star-history.com/?repos=wxtsky%2FCodeIsland&type=date&legend=bottom-right">
 <picture>
   <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/chart?repos=wxtsky/CodeIsland&type=date&theme=dark&legend=top-left" />
   <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/chart?repos=wxtsky/CodeIsland&type=date&legend=top-left" />
   <img alt="Star History Chart" src="https://api.star-history.com/chart?repos=wxtsky/CodeIsland&type=date&legend=top-left" />
 </picture>
</a>

## License

MIT License — see [LICENSE](LICENSE) for details.
