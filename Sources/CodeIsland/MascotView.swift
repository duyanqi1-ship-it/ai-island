import AppKit
import SwiftUI
import CodeIslandCore

// MARK: - Mascot Animation Speed Environment

private struct MascotSpeedKey: EnvironmentKey {
    static let defaultValue: Double = 1.0
}

extension EnvironmentValues {
    var mascotSpeed: Double {
        get { self[MascotSpeedKey.self] }
        set { self[MascotSpeedKey.self] = newValue }
    }
}

/// Routes a CLI source identifier to the correct pixel mascot view.
/// When `globalMascot` is set (non-empty), it overrides the per-tool source.
struct MascotView: View {
    let source: String
    let status: AgentStatus
    var size: CGFloat = 27
    @AppStorage(SettingsKey.mascotSpeed) private var speedPct = SettingsDefaults.mascotSpeed
    @AppStorage(SettingsKey.globalMascot) private var globalMascot = SettingsDefaults.globalMascot

    private var effectiveSource: String {
        globalMascot.isEmpty ? source : globalMascot
    }

    var body: some View {
        Group {
            switch effectiveSource {
            case "custom":
                CustomMascotImageView(size: size)
            case "dragon":
                DragonView(status: status, size: size)
            case "codex":
                DexView(status: status, size: size)
            case "gemini":
                GeminiView(status: status, size: size)
            case "cursor":
                CursorView(status: status, size: size)
            case "copilot":
                CopilotView(status: status, size: size)
            case "qoder":
                QoderView(status: status, size: size)
            case "droid":
                DroidView(status: status, size: size)
            case "codebuddy":
                BuddyView(status: status, size: size)
            case "opencode":
                OpenCodeView(status: status, size: size)
            case "robot":
                RobotView(status: status, size: size)
            default:
                ClawdView(status: status, size: size)
            }
        }
        .environment(\.mascotSpeed, Double(speedPct) / 100.0)
    }
}

/// 用户自选图片：所有状态共用一张静态图（简单可靠；动图 GIF 在 SwiftUI 中支持差，故不推荐）。
struct CustomMascotImageView: View {
    var size: CGFloat = 27
    @AppStorage(SettingsKey.customMascotImagePath) private var path = ""

    var body: some View {
        Group {
            if !path.isEmpty, let img = NSImage(contentsOfFile: path), img.size.width > 0 {
                Image(nsImage: img)
                    .resizable()
                    .interpolation(.high)
                    .aspectRatio(contentMode: .fit)
                    .frame(width: size, height: size)
            } else {
                Image(systemName: "photo.badge.plus")
                    .symbolRenderingMode(.hierarchical)
                    .font(.system(size: max(10, size * 0.42)))
                    .foregroundStyle(.secondary)
                    .frame(width: size, height: size)
            }
        }
    }
}
