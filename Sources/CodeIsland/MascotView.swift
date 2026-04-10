import AppKit
import SwiftUI
import AIIslandCore

// MARK: - Tick periods (menu bar & other animated contexts)

enum MascotAnimationTiming {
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

    /// 会话列表卡片：无 `TimelineView`，用固定相位画一帧「代表姿态」，避免 N 个定时器 + 避免整表每 tick 重建。
    static func frozenTimelinePhase(status: AgentStatus, salt: String, source: String) -> Double {
        let base: Double
        switch status {
        case .idle:
            base = 0.35
        case .processing, .running:
            base = 1.75
        case .waitingApproval, .waitingQuestion:
            base = 0.08
        }
        var h = 0
        for b in (salt + source).utf8 {
            h = (h &* 31) &+ Int(b)
        }
        return base + Double(abs(h % 400)) / 120.0
    }
}

// MARK: - Animation driver (TimelineView OR frozen instant pose)

private struct MascotFrozenTimelineSecondsKey: EnvironmentKey {
    /// 非 nil：不跑 `TimelineView`，直接用该秒值作为动画相位（列表卡片）。
    static let defaultValue: Double? = nil
}

extension EnvironmentValues {
    var mascotFrozenTimelineSeconds: Double? {
        get { self[MascotFrozenTimelineSecondsKey.self] }
        set { self[MascotFrozenTimelineSecondsKey.self] = newValue }
    }
}

/// 有冻结相位时用 `content(t)` 一次；否则用 `TimelineView` 连续驱动。
struct MascotTimelineShell<Content: View>: View {
    enum Mode: Hashable {
        case main
        case overlay
    }
    var mode: Mode = .main
    @ViewBuilder var content: (Double) -> Content

    @Environment(\.mascotFrozenTimelineSeconds) private var frozenSeconds: Double?
    @Environment(\.mascotMainTickPeriod) private var mainP: Double
    @Environment(\.mascotOverlayTickPeriod) private var overlayP: Double
    @Environment(\.mascotSpeed) private var speed: Double

    private var period: Double { mode == .main ? mainP : overlayP }

    var body: some View {
        if let frozen = frozenSeconds {
            content(frozen * speed)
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
    /// `false`：会话列表等场景，定格代表帧、零定时器；`true`：菜单栏全动画。
    var animate: Bool = true
    /// 与 `animate == false` 联用，稳定错开各卡相位（如 `sessionId`）。
    var phaseSalt: String = ""

    @AppStorage(SettingsKey.mascotSpeed) private var speedPct = SettingsDefaults.mascotSpeed
    @AppStorage(SettingsKey.globalMascot) private var globalMascot = SettingsDefaults.globalMascot

    private var effectiveSource: String {
        globalMascot.isEmpty ? source : globalMascot
    }

    var body: some View {
        Group {
            switch effectiveSource {
            case "custom":
                CustomMascotImageView(size: size, animateGIF: animate)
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
        .environment(
            \.mascotFrozenTimelineSeconds,
            animate
                ? nil
                : MascotAnimationTiming.frozenTimelinePhase(status: status, salt: phaseSalt, source: effectiveSource)
        )
    }
}

/// 用户自选图：PNG/JPEG/WebP 静态；GIF 多帧在 AppKit 宿主中播放。小图（≤64px）用最近邻式绘制，放大仍锐利。
struct CustomMascotImageView: View {
    var size: CGFloat = 27
    /// 菜单栏 `true`；会话列表 `false` 时 GIF 只显示首帧。
    var animateGIF: Bool = true
    @AppStorage(SettingsKey.customMascotImagePath) private var path = ""

    var body: some View {
        Group {
            if !path.isEmpty {
                CustomMascotImageHost(path: path, side: size, animateGIF: animateGIF)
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
