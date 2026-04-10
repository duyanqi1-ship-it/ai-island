import Foundation

/// Centralized resolver for CLI tool base directories.
/// Supports per-tool custom directory overrides via UserDefaults.
enum CLIPathResolver {

    /// UserDefaults key for a tool's custom base directory.
    static func settingsKey(for source: String) -> String {
        "customDir_\(source)"
    }

    /// Returns the effective base directory (absolute path) for a CLI tool.
    /// If a custom directory is set and non-empty, returns that; otherwise returns the default.
    static func baseDir(for source: String) -> String {
        let key = settingsKey(for: source)
        if let custom = UserDefaults.standard.string(forKey: key), !custom.isEmpty {
            return (custom as NSString).expandingTildeInPath
        }
        return defaultBaseDir(for: source)
    }

    /// Default base directory (absolute) for each known CLI source.
    static func defaultBaseDir(for source: String) -> String {
        let home = NSHomeDirectory()
        switch source {
        case "claude":    return "\(home)/.claude"
        case "codex":     return "\(home)/.codex"
        case "gemini":    return "\(home)/.gemini"
        case "opencode":  return "\(home)/.config/opencode"
        case "qoder":     return "\(home)/.qoder"
        case "codebuddy": return "\(home)/.codebuddy"
        case "droid":     return "\(home)/.factory"
        case "cursor":    return "\(home)/.cursor"
        case "copilot":   return "\(home)/.copilot"
        default:          return "\(home)/.\(source)"
        }
    }

    /// Returns true if the given source has a user-defined custom directory.
    static func hasCustomDir(for source: String) -> Bool {
        let key = settingsKey(for: source)
        guard let custom = UserDefaults.standard.string(forKey: key) else { return false }
        return !custom.isEmpty
    }

    /// Clear custom directory for a source (revert to default).
    static func clearCustomDir(for source: String) {
        UserDefaults.standard.removeObject(forKey: settingsKey(for: source))
    }

    /// Set custom directory for a source.
    static func setCustomDir(for source: String, path: String) {
        if path.isEmpty {
            clearCustomDir(for: source)
        } else {
            UserDefaults.standard.set(path, forKey: settingsKey(for: source))
        }
    }

    /// OpenCode data directory (separate from its config dir).
    /// Config: ~/.config/opencode  |  Data: ~/.local/share/opencode
    static func opencodeDataDir() -> String {
        let key = "customDir_opencode_data"
        if let custom = UserDefaults.standard.string(forKey: key), !custom.isEmpty {
            return (custom as NSString).expandingTildeInPath
        }
        return NSHomeDirectory() + "/.local/share/opencode"
    }

    /// All sources that support custom directory configuration.
    static let customizableSources = [
        "claude", "codex", "gemini", "opencode",
        "qoder", "codebuddy", "droid", "cursor", "copilot",
    ]

    /// Subpath appended to the base directory for filesystem-event watching.
    private static func watchSubpath(for source: String) -> String {
        switch source {
        case "claude":    return "/projects"
        case "codex":     return "/sessions"
        case "gemini":    return "/tmp"
        case "qoder":     return "/projects"
        case "codebuddy": return "/projects"
        case "droid":     return "/sessions"
        case "cursor":    return "/projects"
        case "copilot":   return "/session-state"
        case "opencode":  return ""   // uses opencodeDataDir() directly
        default:          return ""
        }
    }

    /// Returns the resolved watch root path for a given source.
    /// For opencode uses the data directory; for others uses baseDir + subpath.
    static func watchRoot(for source: String) -> String {
        if source == "opencode" {
            return opencodeDataDir()
        }
        return baseDir(for: source) + watchSubpath(for: source)
    }
}
