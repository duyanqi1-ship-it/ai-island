import AppKit
import SwiftUI
import AIIslandCore

// MARK: - Tick periods (shared by menu bar + session list driver)

enum MascotAnimationTiming {
    /// 速度 0：几乎不刷，避免空转。
    static func mainTickPeriod(speedPct: Int) -> Double {
        if speedPct <= 0 { return 30 }
        let s = Double(speedPct) / 100
        return min(0.2, max(0.045, 0.09 / s))
    }

    static func overlayTickPeriod(speedPct: Int) -> Double {
        if speedPct <= 0 { return 30 }
        let s = Double(speedPct) / 100
        return min(0.24, max(0.055, 0.11 / s))
    }

    /// 会话列表只挂一个 `TimelineView`：取 main/overlay 中更短的周期，睡眠与工作态都够顺滑。
    static func sessionListDriverPeriod(speedPct: Int) -> Double {
        min(mainTickPeriod(speedPct: speedPct), overlayTickPeriod(speedPct: speedPct))
    }
}

// MARK: - Shared clock (one driver replaces N× TimelineView in lists)

private struct MascotSharedReferenceTimeKey: EnvironmentKey {
    static let defaultValue: Double? = nil
}

private struct MascotTimePhaseOffsetKey: EnvironmentKey {
    static let defaultValue: Double = 0
}

extension EnvironmentValues {
    /// 非 nil 时（例如会话列表根上的 `TimelineView`），吉祥物不再各自创建 `TimelineView`，只消费同一时间相位。
    var mascotSharedReferenceTime: Double? {
        get { self[MascotSharedReferenceTimeKey.self] }
        set { self[MascotSharedReferenceTimeKey.self] = newValue }
    }

    /// 共享时钟下各卡片错开相位（秒），避免整列表完全同频。
    var mascotTimePhaseOffset: Double {
        get { self[MascotTimePhaseOffsetKey.self] }
        set { self[MascotTimePhaseOffsetKey.self] = newValue }
    }
}

/// 列表根注入 `mascotSharedReferenceTime` 后，所有卡片吉祥物共用一个调度器，视觉效果与各自 `TimelineView` 一致。
struct MascotTimelineShell<Content: View>: View {
    enum Mode: Hashable {
        case main
        case overlay
    }
    var mode: Mode = .main
    @ViewBuilder var content: (Double) -> Content

    @Environment(\.mascotSharedReferenceTime) private var sharedRef: Double?
    @Environment(\.mascotTimePhaseOffset) private var phaseOffset: Double
    @Environment(\.mascotMainTickPeriod) private var mainP: Double
    @Environment(\.mascotOverlayTickPeriod) private var overlayP: Double
    @Environment(\.mascotSpeed) private var speed: Double

    private var period: Double { mode == .main ? mainP : overlayP }

    var body: some View {
        if let ref = sharedRef {
            content((ref + phaseOffset) * speed)
        } else {
            TimelineView(.periodic(from: .now, by: period)) { ctx in
                content(ctx.date.timeIntervalSinceReferenceDate * speed)
            }
        }
    }
}

// MARK: - Mascot Animation Speed Environment

private struct MascotSpeedKey: EnvironmentKey {
    static let defaultValue: Double = 1.0
}

private struct MascotMainTickPeriodKey: EnvironmentKey {
    static let defaultValue: Double = 0.09
}

private struct MascotOverlayTickPeriodKey: EnvironmentKey {
    static let defaultValue: Double = 0.11
}

extension EnvironmentValues {
    var mascotSpeed: Double {
        get { self[MascotSpeedKey.self] }
        set { self[MascotSpeedKey.self] = newValue }
    }

    var mascotMainTickPeriod: Double {
        get { self[MascotMainTickPeriodKey.self] }
        set { self[MascotMainTickPeriodKey.self] = newValue }
    }

    var mascotOverlayTickPeriod: Double {
        get { self[MascotOverlayTickPeriodKey.self] }
        set { self[MascotOverlayTickPeriodKey.self] = newValue }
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
        .environment(\.mascotMainTickPeriod, MascotAnimationTiming.mainTickPeriod(speedPct: speedPct))
        .environment(\.mascotOverlayTickPeriod, MascotAnimationTiming.overlayTickPeriod(speedPct: speedPct))
    }
}

/// 用户自选图：PNG/JPEG/WebP 静态；GIF 多帧在 AppKit 宿主中播放。小图（≤64px）用最近邻式绘制，放大仍锐利。
struct CustomMascotImageView: View {
    var size: CGFloat = 27
    @AppStorage(SettingsKey.customMascotImagePath) private var path = ""

    var body: some View {
        Group {
            if !path.isEmpty {
                CustomMascotImageHost(path: path, side: size)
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
