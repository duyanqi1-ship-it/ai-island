import SwiftUI
import CodeIslandCore

/// RobotView — Custom pixel-art robot mascot.
/// Square head + antenna + LED eyes + rectangular body + short legs.
/// Three animation states: sleep (idle), work (processing/running), alert (waiting).
struct RobotView: View {
    let status: AgentStatus
    var size: CGFloat = 27
    @State private var alive = false
    @Environment(\.mascotSpeed) private var speed

    // Robot color palette
    private static let bodyC   = Color(red: 0.55, green: 0.60, blue: 0.68)   // steel blue-grey
    private static let headC   = Color(red: 0.62, green: 0.67, blue: 0.75)   // lighter head
    private static let darkC   = Color(red: 0.35, green: 0.40, blue: 0.48)   // joints/details
    private static let eyeOn   = Color(red: 0.15, green: 0.95, blue: 0.55)   // LED green
    private static let eyeOff  = Color(red: 0.10, green: 0.35, blue: 0.20)   // LED dim
    private static let antC    = Color(red: 0.75, green: 0.78, blue: 0.82)   // antenna stem
    private static let alertC  = Color(red: 1.0,  green: 0.24, blue: 0.0)    // alert red
    private static let chestC  = Color(red: 0.20, green: 0.60, blue: 1.0)    // chest indicator
    private static let kbBase  = Color(red: 0.38, green: 0.44, blue: 0.50)
    private static let kbKey   = Color(red: 0.60, green: 0.66, blue: 0.72)
    private static let kbHi    = Color.white

    var body: some View {
        ZStack {
            switch status {
            case .idle:                 sleepScene
            case .processing, .running: workScene
            case .waitingApproval, .waitingQuestion: alertScene
            }
        }
        .frame(width: size, height: size)
        .clipped()
        .onAppear { alive = true }
        .onChange(of: status) {
            alive = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { alive = true }
        }
    }

    // MARK: - Coordinate helper (same pattern as ClawdView)

    private struct V {
        let ox: CGFloat, oy: CGFloat, s: CGFloat, y0: CGFloat

        init(_ sz: CGSize, svgW: CGFloat = 16, svgH: CGFloat = 14, svgY0: CGFloat = 3) {
            s = min(sz.width / svgW, sz.height / svgH)
            ox = (sz.width - svgW * s) / 2
            oy = (sz.height - svgH * s) / 2
            y0 = svgY0
        }
        func r(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, dy: CGFloat = 0) -> CGRect {
            CGRect(x: ox + x * s, y: oy + (y - y0 + dy) * s, width: w * s, height: h * s)
        }
    }

    // MARK: - Drawing helpers

    /// Draw the static robot body at a given vertical offset
    private func drawRobotBody(_ c: GraphicsContext, v: V, dy: CGFloat,
                               eyeColor: Color, eyeScale: CGFloat = 1.0,
                               antennaAngle: CGFloat = 0, chestFlash: Bool = false) {
        // Shadow
        let shadowW: CGFloat = 8 - abs(dy) * 0.2
        c.fill(Path(v.r(4 + (8 - shadowW) / 2, 16, shadowW, 0.8)),
               with: .color(.black.opacity(max(0.08, 0.35 - abs(dy) * 0.02))))

        // Legs (2 short rectangles)
        c.fill(Path(v.r(5,  14, 1.5, 2)), with: .color(Self.darkC))
        c.fill(Path(v.r(9.5, 14, 1.5, 2)), with: .color(Self.darkC))

        // Body (rectangle)
        c.fill(Path(v.r(3.5, 9.5, 9, 5, dy: dy)), with: .color(Self.bodyC))

        // Chest indicator
        let ci = chestFlash ? Self.chestC : Self.darkC
        c.fill(Path(v.r(7, 11, 2, 1.5, dy: dy)), with: .color(ci))

        // Neck
        c.fill(Path(v.r(6.5, 8.5, 3, 1.5, dy: dy)), with: .color(Self.darkC))

        // Head (square)
        c.fill(Path(v.r(3, 4, 10, 5, dy: dy)), with: .color(Self.headC))

        // Eyes (LED)
        let eyeH: CGFloat = 1.8 * eyeScale
        let eyeY: CGFloat = 5.5 + (1.8 - eyeH) / 2
        c.fill(Path(v.r(4.5, eyeY, 2, eyeH, dy: dy)), with: .color(eyeColor))
        c.fill(Path(v.r(9.5, eyeY, 2, eyeH, dy: dy)), with: .color(eyeColor))

        // Mouth (simple line)
        c.fill(Path(v.r(5.5, 7.5, 5, 0.8, dy: dy)), with: .color(Self.darkC))

        // Antenna stem
        let antBaseX: CGFloat = 7.5
        let antBaseY: CGFloat = 4 + dy
        let antLen: CGFloat = 2.5
        let rad = antennaAngle * .pi / 180
        let tipX = antBaseX + sin(rad) * antLen
        let tipY = antBaseY - cos(rad) * antLen

        var antPath = Path()
        antPath.move(to: CGPoint(x: v.ox + antBaseX * v.s, y: v.oy + (antBaseY - v.y0) * v.s))
        antPath.addLine(to: CGPoint(x: v.ox + tipX * v.s, y: v.oy + (tipY - v.y0) * v.s))
        c.stroke(antPath, with: .color(Self.antC), lineWidth: v.s * 0.6)

        // Antenna ball
        let ballR: CGFloat = 0.8 * v.s
        let ballRect = CGRect(
            x: v.ox + tipX * v.s - ballR,
            y: v.oy + (tipY - v.y0) * v.s - ballR,
            width: ballR * 2, height: ballR * 2
        )
        c.fill(Path(ellipseIn: ballRect), with: .color(chestFlash ? Self.eyeOn : Self.antC))
    }

    // MARK: - SLEEP — dim LEDs, antenna sway, floating z's

    private var sleepScene: some View {
        ZStack {
            TimelineView(.periodic(from: .now, by: 0.06)) { ctx in
                sleepCanvas(t: ctx.date.timeIntervalSinceReferenceDate * speed)
            }
            TimelineView(.periodic(from: .now, by: 0.05)) { ctx in
                floatingZs(t: ctx.date.timeIntervalSinceReferenceDate * speed)
            }
        }
    }

    private func sleepCanvas(t: Double) -> some View {
        let breathe = sin(t * 2 * .pi / 4.0)
        let antAngle = sin(t * 2 * .pi / 3.0) * 12
        let eyeBlink = sin(t * 2 * .pi / 2.5)
        let eyeColor = eyeBlink > 0.7 ? Self.eyeOff.opacity(0.9) : Self.eyeOff.opacity(0.4)

        return Canvas { c, sz in
            let v = V(sz)
            drawRobotBody(c, v: v, dy: breathe * 0.3,
                          eyeColor: eyeColor, eyeScale: 0.5,
                          antennaAngle: antAngle)
        }
    }

    private func floatingZs(t: Double) -> some View {
        ZStack {
            ForEach(0..<3, id: \.self) { i in
                floatingZ(t: t, index: i)
            }
        }
    }

    private func floatingZ(t: Double, index: Int) -> some View {
        let ci = Double(index)
        let cycle = 2.8 + ci * 0.3
        let delay = ci * 0.9
        let phase = ((t - delay).truncatingRemainder(dividingBy: cycle)) / cycle
        let p = max(0, phase)
        let fontSize = max(6, size * CGFloat(0.18 + p * 0.10))
        let baseOpacity = 0.7 - ci * 0.1
        let opacity = p < 0.8 ? baseOpacity : (1.0 - p) * 3.5 * baseOpacity
        let xOff = size * CGFloat(0.08 + ci * 0.06 + sin(p * .pi * 2) * 0.03)
        let yOff = -size * CGFloat(0.15 + p * 0.38)
        return Text("z")
            .font(.system(size: fontSize, weight: .black, design: .monospaced))
            .foregroundStyle(.white.opacity(opacity))
            .offset(x: xOff, y: yOff)
    }

    // MARK: - WORK — typing, antenna spin, chest flash, eye scan

    private var workScene: some View {
        TimelineView(.periodic(from: .now, by: 0.03)) { ctx in
            workCanvas(t: ctx.date.timeIntervalSinceReferenceDate * speed)
        }
    }

    private func workCanvas(t: Double) -> some View {
        let bounce = sin(t * 2 * .pi / 0.4) * 0.8
        let antAngle = sin(t * 2 * .pi / 0.6) * 25
        let chestPhase = t.truncatingRemainder(dividingBy: 0.8)
        let chestFlash = chestPhase < 0.4

        let scanPhase = t.truncatingRemainder(dividingBy: 2.0)
        let eyeScan: CGFloat = scanPhase < 1.0 ? 1.0 : 0.7

        // Arm angles for typing
        let armLAngle = sin(t * 2 * .pi / 0.18) * 20 - 30
        let armRAngle = sin(t * 2 * .pi / 0.14) * 20 + 30
        let leftHit = sin(t * 2 * .pi / 0.18) > 0.3
        let rightHit = sin(t * 2 * .pi / 0.14) > 0.3
        let leftKeyCol = Int(t / 0.18) % 3
        let rightKeyCol = 3 + Int(t / 0.14) % 3

        return Canvas { c, sz in
            let v = V(sz)

            // Draw main body
            drawRobotBody(c, v: v, dy: bounce,
                          eyeColor: Self.eyeOn, eyeScale: eyeScan,
                          antennaAngle: antAngle, chestFlash: chestFlash)

            // Keyboard
            c.fill(Path(v.r(0.5, 13, 15, 3.2)), with: .color(Self.kbBase))
            for row in 0..<3 {
                let ky = 13.3 + CGFloat(row) * 0.9
                for col in 0..<6 {
                    let kx = 1.0 + CGFloat(col) * 2.3
                    c.fill(Path(v.r(kx, ky, 1.8, 0.6)), with: .color(Self.kbKey))
                }
            }
            if leftHit {
                let kx = 1.0 + CGFloat(leftKeyCol) * 2.3
                let ky = 13.3 + CGFloat(leftKeyCol % 3) * 0.9
                c.fill(Path(v.r(kx, ky, 1.8, 0.6)), with: .color(Self.kbHi.opacity(0.9)))
            }
            if rightHit {
                let kx = 1.0 + CGFloat(rightKeyCol) * 2.3
                let ky = 13.3 + CGFloat((rightKeyCol - 3) % 3) * 0.9
                c.fill(Path(v.r(kx, ky, 1.8, 0.6)), with: .color(Self.kbHi.opacity(0.9)))
            }

            // Arms (simple rectangles with rotation)
            let armDy = bounce
            drawArm(c, v: v, baseX: 2, baseY: 10.5, angle: armLAngle, dy: armDy, mirror: false)
            drawArm(c, v: v, baseX: 14, baseY: 10.5, angle: armRAngle, dy: armDy, mirror: true)
        }
    }

    private func drawArm(_ c: GraphicsContext, v: V,
                         baseX: CGFloat, baseY: CGFloat,
                         angle: CGFloat, dy: CGFloat, mirror: Bool) {
        let a = angle * .pi / 180
        let ca = cos(a), sa = sin(a)
        let armW: CGFloat = 1.5, armH: CGFloat = 3
        let px = baseX, py = baseY + dy

        let corners: [(CGFloat, CGFloat)] = [
            (0, 0), (armW, 0), (armW, armH), (0, armH)
        ]
        var path = Path()
        for (i, (cx, cy)) in corners.enumerated() {
            let ox = cx - (mirror ? armW : 0)
            let rx = ox * ca - cy * sa + px
            let ry = ox * sa + cy * ca + py
            let pt = CGPoint(x: v.ox + rx * v.s, y: v.oy + (ry - v.y0) * v.s)
            if i == 0 { path.move(to: pt) } else { path.addLine(to: pt) }
        }
        path.closeSubpath()
        c.fill(path, with: .color(Self.darkC))
    }

    // MARK: - ALERT — jump, red antenna flash, "!" mark, pulse glow

    private var alertScene: some View {
        ZStack {
            Circle()
                .fill(Self.alertC.opacity(alive ? 0.12 : 0))
                .frame(width: size * 0.8)
                .blur(radius: size * 0.05)
                .animation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true), value: alive)

            TimelineView(.periodic(from: .now, by: 0.03)) { ctx in
                alertCanvas(t: ctx.date.timeIntervalSinceReferenceDate * speed)
            }
        }
    }

    private func lerp(_ keyframes: [(CGFloat, CGFloat)], at pct: CGFloat) -> CGFloat {
        guard let first = keyframes.first else { return 0 }
        if pct <= first.0 { return first.1 }
        for i in 1..<keyframes.count {
            if pct <= keyframes[i].0 {
                let t = (pct - keyframes[i-1].0) / (keyframes[i].0 - keyframes[i-1].0)
                return keyframes[i-1].1 + (keyframes[i].1 - keyframes[i-1].1) * t
            }
        }
        return keyframes.last?.1 ?? 0
    }

    private func alertCanvas(t: Double) -> some View {
        let cycle = t.truncatingRemainder(dividingBy: 3.0)
        let pct = cycle / 3.0

        let jumpY = lerp([
            (0, 0), (0.05, 0), (0.10, -1),
            (0.15, -9), (0.20, -9), (0.28, 1.2),
            (0.32, -6), (0.36, -6), (0.42, 1.0),
            (0.46, -3), (0.50, -3), (0.56, 0.5),
            (0.62, 0), (1.0, 0),
        ], at: pct)

        let antAngle = lerp([
            (0, 0), (0.05, 0), (0.10, 30), (0.15, -30),
            (0.20, 25), (0.28, -25), (0.32, 20), (0.36, -20),
            (0.42, 15), (0.46, -15), (0.50, 10), (0.56, 0),
            (0.62, 0), (1.0, 0),
        ], at: pct)

        let antFlash = pct > 0.05 && pct < 0.56
        let eyeColor = antFlash ? Self.alertC : Self.eyeOn

        let bangOpacity = lerp([
            (0, 0), (0.05, 1), (0.56, 1), (0.62, 0), (1.0, 0),
        ], at: pct)
        let bangScale = lerp([
            (0, 0.3), (0.05, 1.3), (0.10, 1.0), (0.56, 1.0), (0.62, 0.5), (1.0, 0.5),
        ], at: pct)

        return Canvas { c, sz in
            let v = V(sz, svgH: 16, svgY0: 1)

            drawRobotBody(c, v: v, dy: jumpY,
                          eyeColor: eyeColor, eyeScale: 1.2,
                          antennaAngle: antAngle, chestFlash: antFlash)

            // "!" mark
            if bangOpacity > 0.01 {
                let bw: CGFloat = 1.8 * bangScale
                let bx: CGFloat = 13.5
                let by: CGFloat = 3.5 + jumpY * 0.15
                c.fill(Path(v.r(bx, by, bw, 3.0 * bangScale)),
                       with: .color(Self.alertC.opacity(bangOpacity)))
                c.fill(Path(v.r(bx, by + 3.5 * bangScale, bw, 1.2 * bangScale)),
                       with: .color(Self.alertC.opacity(bangOpacity)))
            }
        }
    }
}
