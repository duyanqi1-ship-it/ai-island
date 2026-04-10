import Foundation

// MARK: - Hook Identifiers

private enum HookId {
    static let current = "ai-island"
    static let legacyNames = ["codeisland", "vibenotch", "vibe-island", "vibeisland"]
    static func isOurs(_ s: String) -> Bool {
        let lower = s.lowercased()
        return lower.contains(current) || legacyNames.contains(where: lower.contains)
    }
}

// MARK: - CLI Definitions

/// Hook entry format variants
enum HookFormat {
    /// Claude Code style: [{matcher, hooks: [{type, command, timeout, async}]}]
    case claude
    /// Codex/Gemini style: [{hooks: [{type, command, timeout}]}]  (no matcher)
    case nested
    /// Cursor style: [{command: "..."}]
    case flat
    /// GitHub Copilot CLI style: [{type, bash, timeoutSec}] with top-level version
    case copilot
}

/// A CLI tool that supports hooks
struct CLIConfig {
    let name: String           // display name
    let source: String         // --source flag value
    let configPath: String     // path to config file (relative to home), used as fallback
    let configKey: String      // top-level JSON key containing hooks ("hooks" for most)
    let format: HookFormat
    let events: [(String, Int, Bool)]  // (eventName, timeout, async)
    /// Events that require a minimum CLI version (eventName → minVersion like "2.1.89")
    var versionedEvents: [String: String] = [:]

    /// Resolved full path — uses custom directory if configured, otherwise default.
    var fullPath: String {
        let base = CLIPathResolver.baseDir(for: source)
        let components = configPath.split(separator: "/")
        if components.count > 1 {
            let relPath = components.dropFirst().joined(separator: "/")
            return "\(base)/\(relPath)"
        }
        return "\(base)/\(configPath)"
    }
    var dirPath: String { (fullPath as NSString).deletingLastPathComponent }
}

struct ConfigInstaller {
    private static var hooksDir: String { CLIPathResolver.baseDir(for: "claude") + "/hooks" }
    private static var bridgePath: String { hooksDir + "/ai-island-bridge" }
    private static var hookScriptPath: String { hooksDir + "/ai-island-hook.sh" }
    private static var hookCommand: String { hooksDir + "/ai-island-hook.sh" }
    private static var bridgeCommand: String { hooksDir + "/ai-island-bridge" }

    // MARK: - All supported CLIs

    static let allCLIs: [CLIConfig] = [
        // Claude Code — uses hook script (with bridge dispatcher + nc fallback)
        CLIConfig(
            name: "Claude Code", source: "claude",
            configPath: ".claude/settings.json", configKey: "hooks",
            format: .claude,
            events: [
                ("UserPromptSubmit", 5, true),
                ("PreToolUse", 5, false),
                ("PostToolUse", 5, true),
                ("PostToolUseFailure", 5, true),
                ("PermissionRequest", 86400, false),
                ("PermissionDenied", 5, true),
                ("Stop", 5, true),
                ("SubagentStart", 5, true),
                ("SubagentStop", 5, true),
                ("SessionStart", 5, false),
                ("SessionEnd", 5, true),
                ("Notification", 86400, false),
                ("PreCompact", 5, true),
            ],
            versionedEvents: [
                "PermissionDenied": "2.1.89",
                "PostToolUseFailure": "2.1.89",
            ]
        ),
        // Codex
        CLIConfig(
            name: "Codex", source: "codex",
            configPath: ".codex/hooks.json", configKey: "hooks",
            format: .nested,
            events: [
                ("SessionStart", 5, false),
                ("UserPromptSubmit", 5, false),
                ("PreToolUse", 5, false),
                ("PostToolUse", 5, false),
                ("Stop", 5, false),
            ]
        ),
        // Gemini CLI — timeout in milliseconds
        CLIConfig(
            name: "Gemini", source: "gemini",
            configPath: ".gemini/settings.json", configKey: "hooks",
            format: .nested,
            events: [
                ("SessionStart", 5000, false),
                ("SessionEnd", 5000, false),
                ("BeforeTool", 5000, false),
                ("AfterTool", 5000, false),
                ("BeforeAgent", 5000, false),
                ("AfterAgent", 5000, false),
            ]
        ),
        // Cursor
        CLIConfig(
            name: "Cursor", source: "cursor",
            configPath: ".cursor/hooks.json", configKey: "hooks",
            format: .flat,
            events: [
                ("beforeSubmitPrompt", 5, false),
                ("beforeShellExecution", 5, false),
                ("afterShellExecution", 5, false),
                ("beforeReadFile", 5, false),
                ("afterFileEdit", 5, false),
                ("beforeMCPExecution", 5, false),
                ("afterMCPExecution", 5, false),
                ("afterAgentThought", 5, false),
                ("afterAgentResponse", 5, false),
                ("stop", 5, false),
            ]
        ),
        // Qoder — Claude Code fork
        CLIConfig(
            name: "Qoder", source: "qoder",
            configPath: ".qoder/settings.json", configKey: "hooks",
            format: .claude,
            events: [
                ("UserPromptSubmit", 5, true),
                ("PreToolUse", 5, false),
                ("PostToolUse", 5, true),
                ("SessionStart", 5, false),
                ("SessionEnd", 5, true),
                ("Stop", 5, true),
                ("SubagentStart", 5, true),
                ("SubagentStop", 5, true),
                ("Notification", 86400, false),
                ("PreCompact", 5, true),
            ]
        ),
        // Factory — Claude Code fork (uses "droid" as source identifier)
        CLIConfig(
            name: "Factory", source: "droid",
            configPath: ".factory/settings.json", configKey: "hooks",
            format: .claude,
            events: [
                ("UserPromptSubmit", 5, true),
                ("PreToolUse", 5, false),
                ("PostToolUse", 5, true),
                ("SessionStart", 5, false),
                ("SessionEnd", 5, true),
                ("Stop", 5, true),
                ("SubagentStart", 5, true),
                ("SubagentStop", 5, true),
                ("Notification", 86400, false),
                ("PreCompact", 5, true),
            ]
        ),
        // CodeBuddy — Claude Code fork
        CLIConfig(
            name: "CodeBuddy", source: "codebuddy",
            configPath: ".codebuddy/settings.json", configKey: "hooks",
            format: .claude,
            events: [
                ("UserPromptSubmit", 5, true),
                ("PreToolUse", 5, false),
                ("PostToolUse", 5, true),
                ("SessionStart", 5, false),
                ("SessionEnd", 5, true),
                ("Stop", 5, true),
                ("SubagentStart", 5, true),
                ("SubagentStop", 5, true),
                ("Notification", 86400, false),
                ("PreCompact", 5, true),
            ]
        ),
        // GitHub Copilot CLI
        CLIConfig(
            name: "Copilot", source: "copilot",
            configPath: ".copilot/hooks/ai-island.json", configKey: "hooks",
            format: .copilot,
            events: [
                ("sessionStart", 5, false),
                ("sessionEnd", 5, true),
                ("userPromptSubmitted", 5, false),
                ("preToolUse", 5, false),
                ("postToolUse", 5, true),
                ("errorOccurred", 5, true),
            ]
        ),
    ]

    /// Non-Claude CLIs (installed via bridge binary directly)
    private static var externalCLIs: [CLIConfig] {
        allCLIs.filter { $0.source != "claude" }
    }

    /// Hook script version — bump this when the script template changes
    private static let hookScriptVersion = 6

    /// Hook script for Claude Code (dispatcher: bridge binary → nc fallback)
    private static var hookScript: String { """
        #!/bin/bash
        # AIIsland hook v\(hookScriptVersion) — native bridge with shell fallback
        BRIDGE="\(bridgePath)"
        if [ -x "$BRIDGE" ]; then
          exec "$BRIDGE" "$@"
        fi
        # Fallback: original shell approach (no binary installed yet)
        SOCK="/tmp/ai-island-$(id -u).sock"
        [ -S "$SOCK" ] || exit 0
        INPUT=$(cat)
        _ITERM_GUID="${ITERM_SESSION_ID##*:}"
        TERM_INFO="\\"_term_app\\":\\"${TERM_PROGRAM:-}\\",\\"_iterm_session\\":\\"${_ITERM_GUID:-}\\",\\"_tty\\":\\"$(tty 2>/dev/null || true)\\",\\"_ppid\\":$PPID"
        PATCHED="${INPUT%\\}},${TERM_INFO}}"
        if echo "$INPUT" | grep -q '"PermissionRequest"'; then
          echo "$PATCHED" | nc -U -w 120 "$SOCK" 2>/dev/null || true
        else
          echo "$PATCHED" | nc -U -w 2 "$SOCK" 2>/dev/null || true
        fi
        """
    }

    // MARK: - OpenCode plugin paths (resolved via CLIPathResolver)

    private static var opencodePluginDir: String { CLIPathResolver.baseDir(for: "opencode") + "/plugins" }
    private static var opencodePluginPath: String { opencodePluginDir + "/ai-island.js" }
    private static var opencodeConfigPath: String { CLIPathResolver.baseDir(for: "opencode") + "/config.json" }

    /// OpenCode `config.json` 里 `plugin` 数组：标准化 file URL，避免 `file://.../a.js` 与带 `./` 的重复注册多条。
    private static func opencodePluginFileRef(forPath path: String) -> String {
        let std = (path as NSString).standardizingPath
        return URL(fileURLWithPath: std).absoluteString
    }

    private static var canonicalOpencodePluginPath: String {
        (opencodePluginPath as NSString).standardizingPath
    }

    private static func opencodePluginPath(fromPluginRef ref: String) -> String? {
        guard let url = URL(string: ref), url.isFileURL else { return nil }
        return (url.path as NSString).standardizingPath
    }

    /// 是否指向本应用安装的 OpenCode 插件文件（同一路径，不同 URL 写法视为同一项）
    private static func isOurOpencodePluginRef(_ ref: String) -> Bool {
        guard let p = opencodePluginPath(fromPluginRef: ref) else { return false }
        return p == canonicalOpencodePluginPath
    }

    /// 安装/卸载时要清掉的条目：旧 vibe、历史文件名、以及当前插件路径（去重用）
    private static func shouldRemoveOpencodePluginRef(_ ref: String) -> Bool {
        if ref.contains("vibe-island") { return true }
        if ref.contains("codeisland-opencode.js") { return true }
        if ref.contains("/plugins/codeisland.js") { return true }
        return isOurOpencodePluginRef(ref)
    }

    private static func dedupeStringsPreservingOrder(_ items: [String]) -> [String] {
        var seen = Set<String>()
        return items.filter { seen.insert($0).inserted }
    }

    /// 清理旧版 CodeIsland 在 ~/.claude/hooks、Copilot、OpenCode 插件路径下的文件名，避免与新版并存。
    private static func removeLegacyHookArtifacts(fm: FileManager) {
        let dir = hooksDir
        for name in ["codeisland-hook.sh", "codeisland-bridge"] {
            let p = "\(dir)/\(name)"
            if fm.fileExists(atPath: p) { try? fm.removeItem(atPath: p) }
        }

        let legacyCopilot = NSHomeDirectory() + "/.copilot/hooks/codeisland.json"
        if fm.fileExists(atPath: legacyCopilot),
           var root = parseJSONFile(at: legacyCopilot, fm: fm) {
            if var hooks = root["hooks"] as? [String: Any] {
                hooks = removeManagedHookEntries(from: hooks)
                root["hooks"] = hooks.isEmpty ? nil : hooks
            }
            if let data = try? JSONSerialization.data(withJSONObject: root, options: [.prettyPrinted, .sortedKeys]) {
                fm.createFile(atPath: legacyCopilot, contents: data)
            }
            if let data = fm.contents(atPath: legacyCopilot),
               let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               obj.isEmpty || (obj["hooks"] as? [String: Any])?.isEmpty == true {
                try? fm.removeItem(atPath: legacyCopilot)
            }
        }

        let legacyOpenCodeJs = opencodePluginDir + "/codeisland.js"
        if fm.fileExists(atPath: legacyOpenCodeJs) { try? fm.removeItem(atPath: legacyOpenCodeJs) }
    }

    // MARK: - Install / Uninstall

    static func install() -> Bool {
        let fm = FileManager.default
        removeLegacyHookArtifacts(fm: fm)

        // Ensure hooks directory
        let hookDir = (hookScriptPath as NSString).deletingLastPathComponent
        try? fm.createDirectory(atPath: hookDir, withIntermediateDirectories: true)

        // Install hook script + bridge binary (shared by all CLIs)
        installHookScript(fm: fm)
        installBridgeBinary(fm: fm)

        // Install hooks for each enabled CLI
        var ok = true
        for cli in allCLIs {
            guard isEnabled(source: cli.source) else { continue }
            if cli.source == "claude" {
                if !installClaudeHooks(cli: cli, fm: fm) { ok = false }
            } else {
                if !installExternalHooks(cli: cli, fm: fm) { ok = false }
            }
        }

        if isEnabled(source: "codex"),
           fm.fileExists(atPath: CLIPathResolver.baseDir(for: "codex")) {
            enableCodexHooksConfig(fm: fm)
        }

        // Install OpenCode plugin
        if isEnabled(source: "opencode") {
            if !installOpencodePlugin(fm: fm) { ok = false }
        }

        return ok
    }

    static func uninstall() {
        let fm = FileManager.default
        try? fm.removeItem(atPath: hookScriptPath)
        try? fm.removeItem(atPath: bridgePath)

        for cli in allCLIs {
            uninstallHooks(cli: cli, fm: fm)
        }

        uninstallOpencodePlugin(fm: fm)
    }

    /// Check if Claude Code hooks are installed
    static func isInstalled() -> Bool {
        let fm = FileManager.default
        guard fm.fileExists(atPath: hookScriptPath) else { return false }
        return isHooksInstalled(for: allCLIs[0], fm: fm)
    }

    /// Check if a specific CLI's hooks are installed
    static func isInstalled(source: String) -> Bool {
        if source == "opencode" { return isOpencodePluginInstalled(fm: FileManager.default) }
        guard let cli = allCLIs.first(where: { $0.source == source }) else { return false }
        return isHooksInstalled(for: cli, fm: FileManager.default)
    }

    /// Check if CLI directory exists (tool is installed on this machine)
    static func cliExists(source: String) -> Bool {
        if source == "opencode" { return FileManager.default.fileExists(atPath: CLIPathResolver.baseDir(for: "opencode")) }
        if source == "copilot" { return FileManager.default.fileExists(atPath: CLIPathResolver.baseDir(for: "copilot")) }
        guard let cli = allCLIs.first(where: { $0.source == source }) else { return false }
        return FileManager.default.fileExists(atPath: cli.dirPath)
    }

    // Keep backward compat
    static func isCodexInstalled() -> Bool { isInstalled(source: "codex") }

    /// 用户是否开启该 CLI（UserDefaults）。**默认关闭**：不装 Hook、不参与会话发现监听。
    static func isEnabled(source: String) -> Bool {
        let key = "cli_enabled_\(source)"
        if UserDefaults.standard.object(forKey: key) == nil { return false }
        return UserDefaults.standard.bool(forKey: key)
    }

    /// Toggle a single CLI on/off: installs or uninstalls its hooks.
    @discardableResult
    static func setEnabled(source: String, enabled: Bool) -> Bool {
        UserDefaults.standard.set(enabled, forKey: "cli_enabled_\(source)")
        let fm = FileManager.default
        let ok: Bool
        if enabled {
            installHookScript(fm: fm)
            installBridgeBinary(fm: fm)
            if source == "opencode" {
                ok = installOpencodePlugin(fm: fm)
            } else if let cli = allCLIs.first(where: { $0.source == source }) {
                if cli.source == "claude" {
                    ok = installClaudeHooks(cli: cli, fm: fm)
                } else {
                    installExternalHooks(cli: cli, fm: fm)
                    if cli.source == "codex" { enableCodexHooksConfig(fm: fm) }
                    ok = isHooksInstalled(for: cli, fm: fm)
                }
            } else {
                ok = false
            }
        } else {
            if source == "opencode" {
                uninstallOpencodePlugin(fm: fm)
            } else if let cli = allCLIs.first(where: { $0.source == source }) {
                uninstallHooks(cli: cli, fm: fm)
            }
            ok = true
        }
        NotificationCenter.default.post(name: .aiIslandCLIEnablementChanged, object: nil)
        return ok
    }

    /// Check all installed CLIs and repair missing hooks. Returns names of repaired CLIs.
    static func verifyAndRepair() -> [String] {
        let fm = FileManager.default
        // Ensure bridge binary and hook script are current
        installBridgeBinary(fm: fm)
        installHookScript(fm: fm)

        var repaired: [String] = []
        for cli in allCLIs {
            guard isEnabled(source: cli.source) else { continue }
            let dirExists = cli.format == .copilot
                ? fm.fileExists(atPath: CLIPathResolver.baseDir(for: cli.source))
                : fm.fileExists(atPath: cli.dirPath)
            guard dirExists else { continue }
            if isHooksInstalled(for: cli, fm: fm) { continue }
            if cli.source == "claude" {
                if installClaudeHooks(cli: cli, fm: fm) {
                    repaired.append(cli.name)
                }
            } else {
                installExternalHooks(cli: cli, fm: fm)
                if cli.source == "codex" { enableCodexHooksConfig(fm: fm) }
                if isHooksInstalled(for: cli, fm: fm) {
                    repaired.append(cli.name)
                }
            }
        }
        if isEnabled(source: "codex"),
           fm.fileExists(atPath: CLIPathResolver.baseDir(for: "codex")) {
            enableCodexHooksConfig(fm: fm)
        }
        // OpenCode plugin
        if isEnabled(source: "opencode"),
           fm.fileExists(atPath: (opencodeConfigPath as NSString).deletingLastPathComponent),
           !isOpencodePluginInstalled(fm: fm) {
            if installOpencodePlugin(fm: fm) { repaired.append("OpenCode") }
        }
        return repaired
    }

    // MARK: - JSONC Support

    /// Strip // and /* */ comments from JSONC, preserving strings
    static func stripJSONComments(_ input: String) -> String {
        var result = ""
        result.reserveCapacity(input.count)
        var i = input.startIndex
        let end = input.endIndex

        while i < end {
            let c = input[i]
            if c == "\"" {
                result.append(c)
                i = input.index(after: i)
                while i < end {
                    let sc = input[i]
                    result.append(sc)
                    if sc == "\\" {
                        i = input.index(after: i)
                        if i < end { result.append(input[i]) }
                    } else if sc == "\"" {
                        break
                    }
                    i = input.index(after: i)
                }
                if i < end { i = input.index(after: i) }
                continue
            }
            let next = input.index(after: i)
            if c == "/" && next < end {
                let nc = input[next]
                if nc == "/" {
                    i = input.index(after: next)
                    while i < end && input[i] != "\n" { i = input.index(after: i) }
                    continue
                } else if nc == "*" {
                    i = input.index(after: next)
                    while i < end {
                        let bi = input.index(after: i)
                        if input[i] == "*" && bi < end && input[bi] == "/" {
                            i = input.index(after: bi)
                            break
                        }
                        i = input.index(after: i)
                    }
                    continue
                }
            }
            result.append(c)
            i = input.index(after: i)
        }
        return result
    }

    /// Parse a JSON file, stripping JSONC comments first
    private static func parseJSONFile(at path: String, fm: FileManager) -> [String: Any]? {
        guard fm.fileExists(atPath: path),
              let data = fm.contents(atPath: path),
              let str = String(data: data, encoding: .utf8) else { return nil }
        let stripped = stripJSONComments(str)
        guard let strippedData = stripped.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: strippedData) as? [String: Any] else { return nil }
        return json
    }

    // MARK: - CLI Version Detection

    /// Detect installed Claude Code version by running `claude --version`
    private static var cachedClaudeVersion: String?
    private static func detectClaudeVersion() -> String? {
        if let cached = cachedClaudeVersion { return cached }
        // Find claude binary — GUI apps don't inherit user's shell PATH
        let candidates = [
            NSHomeDirectory() + "/.local/bin/claude",
            "/usr/local/bin/claude",
        ]
        guard let claudePath = candidates.first(where: { FileManager.default.isExecutableFile(atPath: $0) }) else {
            return nil
        }
        let proc = Process()
        proc.executableURL = URL(fileURLWithPath: claudePath)
        proc.arguments = ["--version"]
        let pipe = Pipe()
        proc.standardOutput = pipe
        proc.standardError = FileHandle.nullDevice
        do {
            try proc.run()
            proc.waitUntilExit()
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            if let output = String(data: data, encoding: .utf8) {
                // Parse "2.1.92 (Claude Code)" → "2.1.92"
                let version = output.trimmingCharacters(in: .whitespacesAndNewlines)
                    .components(separatedBy: " ").first ?? ""
                if !version.isEmpty { cachedClaudeVersion = version }
                return cachedClaudeVersion
            }
        } catch {}
        return nil
    }

    /// Compare semver strings: returns true if `installed` >= `required`
    static func versionAtLeast(_ installed: String, _ required: String) -> Bool {
        let i = installed.split(separator: ".").compactMap { Int($0) }
        let r = required.split(separator: ".").compactMap { Int($0) }
        for idx in 0..<max(i.count, r.count) {
            let iv = idx < i.count ? i[idx] : 0
            let rv = idx < r.count ? r[idx] : 0
            if iv > rv { return true }
            if iv < rv { return false }
        }
        return true // equal
    }

    /// Filter events based on installed CLI version
    private static func compatibleEvents(for cli: CLIConfig) -> [(String, Int, Bool)] {
        guard !cli.versionedEvents.isEmpty else { return cli.events }

        // Only Claude Code needs version checking for now
        guard cli.source == "claude" else { return cli.events }
        let version = detectClaudeVersion()

        return cli.events.filter { (event, _, _) in
            guard let minVer = cli.versionedEvents[event] else { return true }
            guard let version else { return false } // can't detect version → skip risky events
            return versionAtLeast(version, minVer)
        }
    }

    // MARK: - Claude Code (special: uses hook script)

    private static func installClaudeHooks(cli: CLIConfig, fm: FileManager) -> Bool {
        let dir = cli.dirPath
        if !fm.fileExists(atPath: dir) {
            try? fm.createDirectory(atPath: dir, withIntermediateDirectories: true)
        }

        var settings: [String: Any] = [:]
        if let json = parseJSONFile(at: cli.fullPath, fm: fm) {
            settings = json
        }

        var hooks = settings[cli.configKey] as? [String: Any] ?? [:]
        let events = compatibleEvents(for: cli)

        let alreadyInstalled = events.allSatisfy { (event, _, _) in
            guard let entries = hooks[event] as? [[String: Any]] else { return false }
            return entries.contains { entry in
                guard let hookList = entry["hooks"] as? [[String: Any]] else { return false }
                return hookList.contains { ($0["command"] as? String) == hookCommand }
            }
        }
        if alreadyInstalled && !hasStaleAsyncKey(hooks) { return true }

        // Remove all managed hooks first, including legacy Vibe Island entries.
        hooks = removeManagedHookEntries(from: hooks)

        // Re-install only compatible events
        for (event, timeout, _) in events {
            var eventHooks = hooks[event] as? [[String: Any]] ?? []
            let hookEntry: [String: Any] = [
                "type": "command", "command": hookCommand, "timeout": timeout,
            ]
            eventHooks.append(["matcher": "", "hooks": [hookEntry]])
            hooks[event] = eventHooks
        }
        settings[cli.configKey] = hooks

        guard let data = try? JSONSerialization.data(withJSONObject: settings, options: [.prettyPrinted, .sortedKeys]) else {
            return false
        }
        return fm.createFile(atPath: cli.fullPath, contents: data)
    }

    // MARK: - External CLIs (use bridge binary directly)

    @discardableResult
    private static func installExternalHooks(cli: CLIConfig, fm: FileManager) -> Bool {
        if cli.format == .copilot {
            let rootDir = CLIPathResolver.baseDir(for: cli.source)
            guard fm.fileExists(atPath: rootDir) else { return true }
            if !fm.fileExists(atPath: cli.dirPath) {
                try? fm.createDirectory(atPath: cli.dirPath, withIntermediateDirectories: true)
            }
        } else {
            guard fm.fileExists(atPath: cli.dirPath) else { return true } // CLI not installed, skip OK
        }

        var root: [String: Any] = [:]
        if let json = parseJSONFile(at: cli.fullPath, fm: fm) {
            root = json
        }

        var hooks = root[cli.configKey] as? [String: Any] ?? [:]
        // Quote the path in case home directory contains spaces or special characters
        let quotedBridge = bridgeCommand.contains(" ") ? "\"\(bridgeCommand)\"" : bridgeCommand
        let baseCommand = "\(quotedBridge) --source \(cli.source)"

        for (event, timeout, _) in cli.events {
            var eventEntries = hooks[event] as? [[String: Any]] ?? []
            // Remove old hooks before adding fresh ones (ensures reinstall works)
            eventEntries.removeAll { containsOurHook($0) }

            let entry: [String: Any]
            switch cli.format {
            case .claude:
                entry = ["matcher": "*", "hooks": [["type": "command", "command": baseCommand] as [String: Any]]]
            case .nested:
                entry = ["hooks": [["type": "command", "command": baseCommand, "timeout": timeout] as [String: Any]]]
            case .flat:
                entry = ["command": baseCommand]
            case .copilot:
                // Copilot CLI stdin lacks session_id/hook_event_name — pass event name via flag
                let copilotCommand = "\(baseCommand) --event \(event)"
                entry = ["type": "command", "bash": copilotCommand, "timeoutSec": timeout]
            }
            eventEntries.append(entry)
            hooks[event] = eventEntries
        }

        root[cli.configKey] = hooks
        // Copilot CLI requires a top-level "version" field
        if cli.format == .copilot {
            root["version"] = 1
        }
        guard let data = try? JSONSerialization.data(withJSONObject: root, options: [.prettyPrinted, .sortedKeys]) else {
            return false
        }
        return fm.createFile(atPath: cli.fullPath, contents: data)
    }

    // MARK: - Codex config.toml

    @discardableResult
    private static func enableCodexHooksConfig(fm: FileManager) -> Bool {
        let configPath = CLIPathResolver.baseDir(for: "codex") + "/config.toml"
        var contents = ""
        if fm.fileExists(atPath: configPath) {
            contents = (try? String(contentsOfFile: configPath, encoding: .utf8)) ?? ""
        }

        // Already set to true (non-commented) — don't touch
        if contents.range(of: #"(?m)^\s*codex_hooks\s*=\s*true"#, options: .regularExpression) != nil {
            return true
        }

        // Set to false (non-commented) — flip it to true in place
        if contents.range(of: #"(?m)^\s*codex_hooks\s*=\s*false"#, options: .regularExpression) != nil {
            contents = contents.replacingOccurrences(
                of: #"(?m)^\s*codex_hooks\s*=\s*false"#,
                with: "codex_hooks = true",
                options: .regularExpression
            )
            return fm.createFile(atPath: configPath, contents: contents.data(using: .utf8))
        }

        // Not present — insert into [features] section or create it
        var lines = contents.components(separatedBy: "\n")
        if let featIdx = lines.firstIndex(where: { $0.trimmingCharacters(in: .whitespaces) == "[features]" }) {
            // Insert after [features] line
            lines.insert("codex_hooks = true", at: featIdx + 1)
        } else {
            // No [features] section — append one
            if !lines.last!.isEmpty { lines.append("") }
            lines.append("[features]")
            lines.append("codex_hooks = true")
        }
        let result = lines.joined(separator: "\n")
        return fm.createFile(atPath: configPath, contents: result.data(using: .utf8))
    }

    // MARK: - Uninstall (generic)

    private static func uninstallHooks(cli: CLIConfig, fm: FileManager) {
        guard var root = parseJSONFile(at: cli.fullPath, fm: fm),
              var hooks = root[cli.configKey] as? [String: Any] else { return }

        hooks = removeManagedHookEntries(from: hooks)

        root[cli.configKey] = hooks.isEmpty ? nil : hooks
        if let data = try? JSONSerialization.data(withJSONObject: root, options: [.prettyPrinted, .sortedKeys]) {
            fm.createFile(atPath: cli.fullPath, contents: data)
        }
    }

    // MARK: - Detection helpers

    static func removeManagedHookEntries(from hooks: [String: Any]) -> [String: Any] {
        var cleaned = hooks
        for (event, value) in cleaned {
            guard var entries = value as? [[String: Any]] else { continue }
            entries.removeAll { containsOurHook($0) }
            if entries.isEmpty {
                cleaned.removeValue(forKey: event)
            } else {
                cleaned[event] = entries
            }
        }
        return cleaned
    }

    private static func isHooksInstalled(for cli: CLIConfig, fm: FileManager) -> Bool {
        guard let root = parseJSONFile(at: cli.fullPath, fm: fm),
              let hooks = root[cli.configKey] as? [String: Any] else { return false }
        // Check that ALL required events have our hook installed, not just any one
        let allPresent = cli.events.allSatisfy { (event, _, _) in
            guard let entries = hooks[event] as? [[String: Any]] else { return false }
            return entries.contains { containsOurHook($0) }
        }
        guard allPresent else { return false }
        // Also check for stale "async" keys that need cleanup
        if hasStaleAsyncKey(hooks) { return false }
        return true
    }

    /// Detect legacy hook entries with invalid "async" key
    private static func hasStaleAsyncKey(_ hooks: [String: Any]) -> Bool {
        for (_, value) in hooks {
            guard let entries = value as? [[String: Any]] else { continue }
            for entry in entries where containsOurHook(entry) {
                if let hookList = entry["hooks"] as? [[String: Any]] {
                    if hookList.contains(where: { $0["async"] != nil }) { return true }
                }
            }
        }
        return false
    }

    /// Check if a hook entry contains our hook command
    private static func containsOurHook(_ entry: [String: Any]) -> Bool {
        // Claude/nested format: entry.hooks[].command
        if let hookList = entry["hooks"] as? [[String: Any]] {
            return hookList.contains {
                let cmd = $0["command"] as? String ?? ""
                return HookId.isOurs(cmd)
            }
        }
        // Flat format: entry.command
        if let cmd = entry["command"] as? String, HookId.isOurs(cmd) { return true }
        // Copilot format: entry.bash
        if let cmd = entry["bash"] as? String, HookId.isOurs(cmd) { return true }
        return false
    }

    // MARK: - Bridge & Hook Script

    private static func installHookScript(fm: FileManager) {
        let needsUpdate: Bool
        if fm.fileExists(atPath: hookScriptPath) {
            if let existing = fm.contents(atPath: hookScriptPath),
               let str = String(data: existing, encoding: .utf8) {
                // Update if script doesn't contain bridge dispatcher OR version is outdated
                let hasCurrentVersion = str.contains("# AIIsland hook v\(hookScriptVersion)")
                needsUpdate = !hasCurrentVersion
            } else {
                needsUpdate = true
            }
        } else {
            needsUpdate = true
        }
        if needsUpdate {
            fm.createFile(atPath: hookScriptPath, contents: Data(hookScript.utf8))
            chmod(hookScriptPath, 0o755)
        }
    }

    private static func installBridgeBinary(fm: FileManager) {
        guard let execPath = Bundle.main.executablePath else { return }
        let execDir = (execPath as NSString).deletingLastPathComponent
        let contentsDir = (execDir as NSString).deletingLastPathComponent
        var srcPath = contentsDir + "/Helpers/ai-island-bridge"
        if !fm.fileExists(atPath: srcPath) { srcPath = execDir + "/ai-island-bridge" }
        guard fm.fileExists(atPath: srcPath) else { return }

        // Atomic replace: copy to temp file first, then rename (overwrites atomically)
        let tmpPath = bridgePath + ".tmp.\(ProcessInfo.processInfo.processIdentifier)"
        do {
            try? fm.removeItem(atPath: tmpPath)
            try fm.copyItem(atPath: srcPath, toPath: tmpPath)
            chmod(tmpPath, 0o755)
            // Strip quarantine xattr so Gatekeeper won't block the binary
            stripQuarantine(tmpPath)
            _ = try fm.replaceItemAt(URL(fileURLWithPath: bridgePath), withItemAt: URL(fileURLWithPath: tmpPath))
        } catch {
            // replaceItemAt fails if destination doesn't exist yet — fall back to rename
            try? fm.moveItem(atPath: tmpPath, toPath: bridgePath)
            chmod(bridgePath, 0o755)
        }
        // Ensure final binary is free of quarantine (covers both paths above)
        stripQuarantine(bridgePath)
    }

    /// Remove com.apple.quarantine xattr so Gatekeeper won't block the binary.
    /// Copied binaries inherit quarantine from the source app bundle.
    private static func stripQuarantine(_ path: String) {
        removexattr(path, "com.apple.quarantine", 0)
    }

    // MARK: - OpenCode Plugin

    /// The JS plugin source — embedded as resource or bundled alongside
    private static func opencodePluginSource() -> String? {
        // Try SPM resource bundle (where build actually places it)
        if let url = Bundle.appModule.url(forResource: "ai-island-opencode", withExtension: "js", subdirectory: "Resources"),
           let src = try? String(contentsOf: url) { return src }
        // Fallback: try without subdirectory
        if let url = Bundle.appModule.url(forResource: "ai-island-opencode", withExtension: "js"),
           let src = try? String(contentsOf: url) { return src }
        return nil
    }

    @discardableResult
    private static func installOpencodePlugin(fm: FileManager) -> Bool {
        // Only install if opencode config dir exists
        let configDir = (opencodeConfigPath as NSString).deletingLastPathComponent
        guard fm.fileExists(atPath: configDir) else { return true } // not installed, skip silently

        // Clean up old vibe-island plugin
        let oldPlugin = opencodePluginDir + "/vibe-island.js"
        if fm.fileExists(atPath: oldPlugin) { try? fm.removeItem(atPath: oldPlugin) }

        // Write plugin JS
        guard let source = opencodePluginSource() else { return false }
        try? fm.createDirectory(atPath: opencodePluginDir, withIntermediateDirectories: true)
        guard fm.createFile(atPath: opencodePluginPath, contents: Data(source.utf8)) else { return false }

        // Register in opencode config.json（去掉历史/路径变体，只保留一条，避免多次启动后 plugin 数组堆重复项）
        let pluginRef = opencodePluginFileRef(forPath: opencodePluginPath)
        var config: [String: Any] = [:]
        if let data = fm.contents(atPath: opencodeConfigPath),
           let parsed = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            config = parsed
        }
        var plugins = config["plugin"] as? [String] ?? []
        plugins.removeAll { shouldRemoveOpencodePluginRef($0) }
        if !plugins.contains(pluginRef) { plugins.append(pluginRef) }
        plugins = dedupeStringsPreservingOrder(plugins)
        config["plugin"] = plugins
        if let data = try? JSONSerialization.data(withJSONObject: config, options: [.prettyPrinted, .sortedKeys]) {
            fm.createFile(atPath: opencodeConfigPath, contents: data)
        }
        return true
    }

    private static func uninstallOpencodePlugin(fm: FileManager) {
        try? fm.removeItem(atPath: opencodePluginPath)
        // Remove from config
        guard let data = fm.contents(atPath: opencodeConfigPath),
              var config = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              var plugins = config["plugin"] as? [String] else { return }
        plugins.removeAll { shouldRemoveOpencodePluginRef($0) }
        plugins = dedupeStringsPreservingOrder(plugins)
        config["plugin"] = plugins.isEmpty ? nil : plugins
        if let data = try? JSONSerialization.data(withJSONObject: config, options: [.prettyPrinted, .sortedKeys]) {
            fm.createFile(atPath: opencodeConfigPath, contents: data)
        }
    }

    /// Current OpenCode plugin version — bump when ai-island-opencode.js changes
    private static let opencodePluginVersion = "v2"

    private static func isOpencodePluginInstalled(fm: FileManager) -> Bool {
        guard fm.fileExists(atPath: opencodePluginPath),
              let data = fm.contents(atPath: opencodeConfigPath),
              let config = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let plugins = config["plugin"] as? [String] else { return false }
        guard plugins.contains(where: { isOurOpencodePluginRef($0) }) else { return false }
        // Check version: if installed plugin is outdated, report as not installed to trigger update
        if let existing = fm.contents(atPath: opencodePluginPath),
           let str = String(data: existing, encoding: .utf8) {
            return str.contains("// version: \(opencodePluginVersion)")
        }
        return false
    }
}

extension Notification.Name {
    /// CLI 开关或自定义配置目录变更 — AppState 据此重启 FSEvent 监听根目录。
    static let aiIslandCLIEnablementChanged = Notification.Name("AIIslandCLIEnablementChanged")
}
