import SwiftUI
import CodeIslandCore

/// 绿色像素喷火龙 — 按 `AgentStatus` 切换动作（空闲 / 干活 / 等待）。
/// 单路 `TimelineView`，刷新间隔略慢于旧吉祥物，减轻 CPU。
struct DragonView: View {
    let status: AgentStatus
    var size: CGFloat = 27
    @Environment(\.mascotSpeed) private var speed

    private static let scaleGreen = Color(red: 0.22, green: 0.72, blue: 0.38)
    private static let scaleDark = Color(red: 0.08, green: 0.42, blue: 0.22)
    private static let belly = Color(red: 0.55, green: 0.88, blue: 0.55)
    private static let flameCore = Color(red: 1.0, green: 0.85, blue: 0.2)
    private static let flameOuter = Color(red: 1.0, green: 0.45, blue: 0.12)
    private static let horn = Color(red: 0.95, green: 0.82, blue: 0.35)

    private struct V {
        let ox: CGFloat, oy: CGFloat, s: CGFloat, y0: CGFloat
        init(_ sz: CGSize, svgW: CGFloat = 16, svgH: CGFloat = 14, svgY0: CGFloat = 2.5) {
            s = min(sz.width / svgW, sz.height / svgH)
            ox = (sz.width - svgW * s) / 2
            oy = (sz.height - svgH * s) / 2
            y0 = svgY0
        }
        func r(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, dy: CGFloat = 0) -> CGRect {
            CGRect(x: ox + x * s, y: oy + (y - y0 + dy) * s, width: w * s, height: h * s)
        }
    }

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.08)) { ctx in
            let t = ctx.date.timeIntervalSinceReferenceDate * speed
            Canvas { c, sz in
                let v = V(sz)
                switch status {
                case .idle:
                    drawIdle(c, v: v, t: t)
                case .processing, .running:
                    drawWork(c, v: v, t: t)
                case .waitingApproval, .waitingQuestion:
                    drawAlert(c, v: v, t: t)
                }
            }
        }
        .frame(width: size, height: size)
        .clipped()
    }

    // MARK: - Idle：趴着睡，尾焰微弱

    private func drawIdle(_ c: GraphicsContext, v: V, t: Double) {
        let bob = sin(t * 1.8) * 0.35
        drawTail(c, v: v, dy: bob, flame: 0.25, t: t)
        drawBody(c, v: v, dy: bob)
        drawHead(c, v: v, dy: bob, eyesOpen: false, mouthOpen: 0)
        drawWings(c, v: v, dy: bob, flap: 0.08)
    }

    // MARK: - Work：翅膀扇动 + 小口喷火

    private func drawWork(_ c: GraphicsContext, v: V, t: Double) {
        let bob = sin(t * 5) * 0.45
        let flap = abs(sin(t * 6.5))
        drawTail(c, v: v, dy: bob, flame: 0.55 + flap * 0.25, t: t)
        drawBody(c, v: v, dy: bob)
        drawWings(c, v: v, dy: bob, flap: 0.35 + flap * 0.45)
        drawHead(c, v: v, dy: bob, eyesOpen: true, mouthOpen: 0.35 + flap * 0.4)
        drawBreath(c, v: v, dy: bob, phase: t, strong: false)
    }

    // MARK: - Alert：抬头 + 尾焰旺 + 明显喷火

    private func drawAlert(_ c: GraphicsContext, v: V, t: Double) {
        let bob = sin(t * 8) * 0.65
        let flap = abs(sin(t * 10))
        drawTail(c, v: v, dy: bob - 0.3, flame: 0.85 + flap * 0.15, t: t)
        drawBody(c, v: v, dy: bob - 0.2)
        drawWings(c, v: v, dy: bob - 0.15, flap: 0.5 + flap * 0.35)
        drawHead(c, v: v, dy: bob - 0.25, eyesOpen: true, mouthOpen: 0.75)
        drawBreath(c, v: v, dy: bob - 0.25, phase: t * 1.4, strong: true)
    }

    // MARK: - Parts

    private func drawBody(_ c: GraphicsContext, v: V, dy: CGFloat) {
        c.fill(Path(v.r(5, 9, 7, 5, dy: dy)), with: .color(Self.scaleGreen))
        c.fill(Path(v.r(6, 10.5, 5, 3, dy: dy)), with: .color(Self.belly.opacity(0.9)))
        c.stroke(Path(v.r(5, 9, 7, 5, dy: dy)), with: .color(Self.scaleDark), lineWidth: v.s * 0.45)
        c.fill(Path(v.r(6.5, 14, 1.4, 1.8, dy: dy)), with: .color(Self.scaleDark))
        c.fill(Path(v.r(9.2, 14, 1.4, 1.8, dy: dy)), with: .color(Self.scaleDark))
    }

    private func drawHead(_ c: GraphicsContext, v: V, dy: CGFloat, eyesOpen: Bool, mouthOpen: CGFloat) {
        c.fill(Path(v.r(2.5, 4, 6.5, 5, dy: dy)), with: .color(Self.scaleGreen))
        c.stroke(Path(v.r(2.5, 4, 6.5, 5, dy: dy)), with: .color(Self.scaleDark), lineWidth: v.s * 0.45)
        c.fill(Path(v.r(2, 5.5, 2.2, 1.2, dy: dy)), with: .color(Self.horn))
        // 吻部
        c.fill(Path(v.r(1.2, 6.2, 2, 2, dy: dy)), with: .color(Self.scaleGreen))
        c.stroke(Path(v.r(1.2, 6.2, 2, 2, dy: dy)), with: .color(Self.scaleDark), lineWidth: v.s * 0.35)

        if eyesOpen {
            c.fill(Path(v.r(4.2, 5.2, 1.6, 1.5, dy: dy)), with: .color(.white))
            c.fill(Path(v.r(4.45, 5.45, 1, 1, dy: dy)), with: .color(.black))
            c.fill(Path(v.r(6.2, 5.2, 1.6, 1.5, dy: dy)), with: .color(.white))
            c.fill(Path(v.r(6.35, 5.45, 1, 1, dy: dy)), with: .color(.black))
        } else {
            c.stroke(
                Path { p in
                    let r1 = v.r(4.2, 5.8, 1.8, 0.35, dy: dy)
                    p.move(to: CGPoint(x: r1.minX, y: r1.midY))
                    p.addLine(to: CGPoint(x: r1.maxX, y: r1.midY))
                },
                with: .color(Self.scaleDark),
                lineWidth: v.s * 0.4
            )
            c.stroke(
                Path { p in
                    let r2 = v.r(6, 5.8, 1.8, 0.35, dy: dy)
                    p.move(to: CGPoint(x: r2.minX, y: r2.midY))
                    p.addLine(to: CGPoint(x: r2.maxX, y: r2.midY))
                },
                with: .color(Self.scaleDark),
                lineWidth: v.s * 0.4
            )
        }

        if mouthOpen > 0.05 {
            let h = 1.2 * mouthOpen
            c.fill(Path(v.r(1.4, 7.2, 1.6, h, dy: dy)), with: .color(Self.scaleDark.opacity(0.85)))
        }
    }

    private func drawWings(_ c: GraphicsContext, v: V, dy: CGFloat, flap: CGFloat) {
        let lift = flap * 2.2
        var leftWing = Path()
        leftWing.move(to: CGPoint(x: v.ox + 6 * v.s, y: v.oy + (8.5 - v.y0 + dy) * v.s))
        leftWing.addLine(to: CGPoint(x: v.ox + 3.2 * v.s, y: v.oy + (6.5 - lift - v.y0 + dy) * v.s))
        leftWing.addLine(to: CGPoint(x: v.ox + 5 * v.s, y: v.oy + (9.5 - v.y0 + dy) * v.s))
        leftWing.closeSubpath()
        c.fill(leftWing, with: .color(Self.scaleGreen))
        c.stroke(leftWing, with: .color(Self.scaleDark), lineWidth: v.s * 0.35)

        var rightWing = Path()
        rightWing.move(to: CGPoint(x: v.ox + 8 * v.s, y: v.oy + (8.2 - v.y0 + dy) * v.s))
        rightWing.addLine(to: CGPoint(x: v.ox + 10.5 * v.s, y: v.oy + (6.2 - lift * 0.9 - v.y0 + dy) * v.s))
        rightWing.addLine(to: CGPoint(x: v.ox + 8.8 * v.s, y: v.oy + (9.2 - v.y0 + dy) * v.s))
        rightWing.closeSubpath()
        c.fill(rightWing, with: .color(Self.scaleGreen.opacity(0.92)))
        c.stroke(rightWing, with: .color(Self.scaleDark), lineWidth: v.s * 0.35)
    }

    private func drawTail(_ c: GraphicsContext, v: V, dy: CGFloat, flame: CGFloat, t: Double) {
        var tail = Path()
        tail.move(to: CGPoint(x: v.ox + 11.5 * v.s, y: v.oy + (11 - v.y0 + dy) * v.s))
        tail.addQuadCurve(
            to: CGPoint(x: v.ox + 14.2 * v.s, y: v.oy + (6.5 - v.y0 + dy) * v.s),
            control: CGPoint(x: v.ox + 13.5 * v.s, y: v.oy + (9.5 - v.y0 + dy) * v.s)
        )
        c.stroke(tail, with: .color(Self.scaleDark), lineWidth: v.s * 0.55)

        let flicker = 0.85 + 0.15 * sin(t * 11)
        let fr = v.s * (1.1 + flame * 0.9) * flicker
        let tipX = v.ox + 14.4 * v.s
        let tipY = v.oy + (6.2 - v.y0 + dy) * v.s
        c.fill(
            Path(ellipseIn: CGRect(x: tipX - fr, y: tipY - fr, width: fr * 2, height: fr * 2.2)),
            with: .color(Self.flameOuter.opacity(Double(flame)))
        )
        c.fill(
            Path(ellipseIn: CGRect(x: tipX - fr * 0.55, y: tipY - fr * 0.5, width: fr * 1.1, height: fr * 1.2)),
            with: .color(Self.flameCore.opacity(Double(min(1, flame + 0.2))))
        )
    }

    private func drawBreath(_ c: GraphicsContext, v: V, dy: CGFloat, phase: Double, strong: Bool) {
        let baseX: CGFloat = 0.6
        let baseY: CGFloat = 6.8
        let count = strong ? 4 : 3
        for i in 0..<count {
            let off = Double(i) * 0.35
            let p = (sin(phase * 4 + off) * 0.5 + 0.5) * (strong ? 1.0 : 0.65)
            let r: CGFloat = (strong ? 0.85 : 0.55) * CGFloat(p)
            let ox = baseX - CGFloat(i) * 0.55 - CGFloat(p) * 0.2
            let oy = baseY + CGFloat(i) * 0.25
            let rect = v.r(ox, oy, r * 2, r * 1.8, dy: dy)
            c.fill(Path(ellipseIn: rect), with: .color(Self.flameOuter.opacity(0.35 + p * 0.45)))
            c.fill(
                Path(ellipseIn: rect.insetBy(dx: rect.width * 0.15, dy: rect.height * 0.15)),
                with: .color(Self.flameCore.opacity(0.4 + p * 0.35))
            )
        }
    }
}
