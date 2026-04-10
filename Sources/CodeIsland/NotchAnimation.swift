import SwiftUI
import CodeIslandCore

enum NotchAnimation {
    /// 展开面板：微弹，有少许回弹感
    static let open = Animation.spring(response: 0.38, dampingFraction: 0.78)
    /// 收起面板：临界阻尼，无过冲（防止 NotchPanelShape 底边露出刘海）
    static let close = Animation.spring(response: 0.32, dampingFraction: 1.0)
    /// 通知弹出：快速弹跳，用于 completion/approval 自动展开
    static let pop = Animation.spring(response: 0.28, dampingFraction: 0.65)
    /// 微交互：hover 状态变化、按钮高亮等
    static let micro = Animation.easeOut(duration: 0.1)
    /// 列表项入场 stagger 效果
    static func stagger(index: Int) -> Animation {
        .spring(response: 0.35, dampingFraction: 0.8)
        .delay(Double(index) * 0.04)
    }
    /// 卡片内容过渡
    static let cardContent = Animation.easeInOut(duration: 0.2)
}

// MARK: - Design Tokens

/// Unified color palette for modern dark-theme UI with glassmorphism
enum IslandColors {
    static let background = Color(red: 0.05, green: 0.05, blue: 0.07)

    // Card: layered glass effect
    static let cardBackground = LinearGradient(
        colors: [Color.white.opacity(0.07), Color.white.opacity(0.03)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let cardHover = LinearGradient(
        colors: [Color.white.opacity(0.14), Color.white.opacity(0.06)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let cardBorder = Color.white.opacity(0.10)
    static let cardInnerGlow = Color.white.opacity(0.04)

    // Flat versions for non-gradient contexts
    static let cardBgFlat = Color.white.opacity(0.06)
    static let cardHoverFlat = Color.white.opacity(0.12)

    static let accentBlue = Color(red: 0.40, green: 0.68, blue: 1.0)
    static let accentGreen = Color(red: 0.35, green: 0.90, blue: 0.50)
    static let accentOrange = Color(red: 1.0, green: 0.65, blue: 0.25)
    static let accentRed = Color(red: 1.0, green: 0.42, blue: 0.42)
    static let accentYellow = Color(red: 1.0, green: 0.75, blue: 0.30)
    static let accentPurple = Color(red: 0.75, green: 0.55, blue: 1.0)
    static let accentCyan = Color(red: 0.30, green: 0.85, blue: 0.90)

    static let textPrimary = Color.white.opacity(0.94)
    static let textSecondary = Color.white.opacity(0.60)
    static let textTertiary = Color.white.opacity(0.35)

    static func statusColor(_ status: AgentStatus, interrupted: Bool = false) -> Color {
        if interrupted { return accentOrange }
        switch status {
        case .processing, .running: return accentGreen
        case .waitingApproval, .waitingQuestion: return accentOrange
        case .idle: return Color.white.opacity(0.45)
        }
    }

    static func statusBarColor(_ status: AgentStatus, interrupted: Bool = false) -> Color {
        if interrupted { return accentRed }
        switch status {
        case .processing, .running: return accentBlue
        case .waitingApproval, .waitingQuestion: return accentOrange
        case .idle: return Color.white.opacity(0.12)
        }
    }

    /// Subtle glow color for status bar shimmer
    static func statusGlow(_ status: AgentStatus, interrupted: Bool = false) -> Color {
        statusBarColor(status, interrupted: interrupted).opacity(0.35)
    }
}

// MARK: - Blur + Fade transition

private struct BlurFadeModifier: ViewModifier {
    let active: Bool
    func body(content: Content) -> some View {
        content
            .compositingGroup()
            .blur(radius: active ? 5 : 0)
            .opacity(active ? 0 : 1)
    }
}

extension AnyTransition {
    /// Blur out + fade — smoother than plain opacity for notch content switches.
    static var blurFade: AnyTransition {
        .modifier(
            active: BlurFadeModifier(active: true),
            identity: BlurFadeModifier(active: false)
        )
    }
}

// MARK: - MorphText — blur morph on text change

/// Text that briefly blurs when its content changes, creating a smooth "morph" effect.
struct MorphText: View {
    let text: String
    var font: Font = .system(size: 12)
    var color: Color = .white
    var lineLimit: Int? = 1

    @State private var displayed: String
    @State private var blur: CGFloat = 0
    @State private var generation = 0

    init(text: String, font: Font = .system(size: 12), color: Color = .white, lineLimit: Int? = 1) {
        self.text = text
        self.font = font
        self.color = color
        self.lineLimit = lineLimit
        _displayed = State(initialValue: text)
    }

    var body: some View {
        Text(displayed)
            .font(font)
            .foregroundStyle(color)
            .lineLimit(lineLimit)
            .blur(radius: blur * 4)
            .opacity(1 - blur * 0.15)
            .compositingGroup()
            .onChange(of: text) { _, newText in
                guard newText != displayed else { return }
                generation += 1
                let gen = generation
                withAnimation(.easeOut(duration: 0.1)) { blur = 1 }
                Task { @MainActor in
                    try? await Task.sleep(for: .milliseconds(60))
                    guard gen == generation else { return }
                    displayed = newText
                    withAnimation(.easeOut(duration: 0.15)) { blur = 0 }
                }
            }
    }
}
