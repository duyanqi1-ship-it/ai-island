import AppKit
import ImageIO
import SwiftUI

/// 小图放大时关闭插值，保持像素风锐利（与内置像素角色一致）。
final class CrispMascotImageView: NSImageView {
    var preferSharpPixelScaling = false

    override func draw(_ dirtyRect: NSRect) {
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current?.imageInterpolation = preferSharpPixelScaling ? .none : .high
        super.draw(dirtyRect)
        NSGraphicsContext.restoreGraphicsState()
    }
}

/// 自选吉祥物：GIF 多帧播放；PNG/JPEG/WebP 单帧静态。定时器走 `.common` 避免滚动时卡住。
final class CustomMascotGIFPlayer {
    private var timer: Timer?
    private weak var imageView: CrispMascotImageView?
    private var frames: [(image: NSImage, delay: TimeInterval)] = []

    func stop() {
        timer?.invalidate()
        timer = nil
        frames = []
        imageView = nil
    }

    /// `animated == false` 时多帧 GIF 只显示第一帧，不创建 `Timer`（会话列表等场景）。
    func play(url: URL, imageView: CrispMascotImageView, animated: Bool = true) {
        stop()
        self.imageView = imageView

        guard let src = CGImageSourceCreateWithURL(url as CFURL, nil) else {
            loadFallbackNSImage(url: url, imageView: imageView)
            return
        }

        let count = CGImageSourceGetCount(src)
        if count == 0 {
            loadFallbackNSImage(url: url, imageView: imageView)
            return
        }

        if count > 1, !animated {
            guard let cg = CGImageSourceCreateImageAtIndex(src, 0, nil) else {
                loadFallbackNSImage(url: url, imageView: imageView)
                return
            }
            applyPixelScalingHint(imageView: imageView, pixelMax: max(cg.width, cg.height))
            imageView.image = NSImage(cgImage: cg, size: NSSize(width: cg.width, height: cg.height))
            return
        }

        if count == 1 {
            guard let cg = CGImageSourceCreateImageAtIndex(src, 0, nil) else {
                loadFallbackNSImage(url: url, imageView: imageView)
                return
            }
            applyPixelScalingHint(imageView: imageView, pixelMax: max(cg.width, cg.height))
            imageView.image = NSImage(cgImage: cg, size: NSSize(width: cg.width, height: cg.height))
            return
        }

        var built: [(NSImage, TimeInterval)] = []
        built.reserveCapacity(count)
        var maxPx = 0
        for i in 0..<count {
            guard let cg = CGImageSourceCreateImageAtIndex(src, i, nil) else { continue }
            maxPx = max(maxPx, max(cg.width, cg.height))
            let delay = Self.delayForFrame(src: src, index: i)
            let img = NSImage(cgImage: cg, size: NSSize(width: cg.width, height: cg.height))
            built.append((img, delay))
        }

        guard !built.isEmpty else {
            loadFallbackNSImage(url: url, imageView: imageView)
            return
        }

        applyPixelScalingHint(imageView: imageView, pixelMax: maxPx)
        frames = built
        showFrame(at: 0)
    }

    private func loadFallbackNSImage(url: URL, imageView: CrispMascotImageView) {
        guard let img = NSImage(contentsOf: url), img.size.width > 0 else {
            imageView.image = nil
            return
        }
        var proposed = NSRect(origin: .zero, size: img.size)
        let cg = img.cgImage(forProposedRect: &proposed, context: nil, hints: nil)
        let px = max(cg?.width ?? 0, cg?.height ?? 0)
        applyPixelScalingHint(imageView: imageView, pixelMax: px > 0 ? px : 256)
        imageView.image = img
    }

    private func applyPixelScalingHint(imageView: CrispMascotImageView, pixelMax: Int) {
        imageView.preferSharpPixelScaling = pixelMax > 0 && pixelMax <= 64
    }

    private static func delayForFrame(src: CGImageSource, index: Int) -> TimeInterval {
        guard let props = CGImageSourceCopyPropertiesAtIndex(src, index, nil) as? [CFString: Any] else {
            return 0.1
        }
        let gif = props[kCGImagePropertyGIFDictionary] as? [CFString: Any]
        let unclamped = gif?[kCGImagePropertyGIFUnclampedDelayTime] as? Double
        let clamped = gif?[kCGImagePropertyGIFDelayTime] as? Double
        let d = unclamped ?? clamped ?? 0.1
        if d < 0.019 { return 0.1 }
        return max(d, 0.02)
    }

    private func showFrame(at index: Int) {
        guard index < frames.count, let iv = imageView else { return }
        let (img, delay) = frames[index]
        iv.image = img
        let next = (index + 1) % frames.count
        timer = Timer.scheduledTimer(withTimeInterval: delay, repeats: false) { [weak self] _ in
            self?.showFrame(at: next)
        }
        if let t = timer {
            RunLoop.main.add(t, forMode: .common)
        }
    }
}

/// AppKit 宿主：自选图/GIF 在刘海与设置里尺寸一致、GIF 可动。
struct CustomMascotImageHost: NSViewRepresentable {
    let path: String
    let side: CGFloat
    /// 会话列表等传 `false`，GIF 只显示首帧。
    var animateGIF: Bool = true

    final class Coordinator {
        var player: CustomMascotGIFPlayer?
        var lastPath: String = ""
        var lastAnimateGIF: Bool = true
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    func makeNSView(context: Context) -> CrispMascotImageView {
        let v = CrispMascotImageView(frame: .zero)
        v.imageScaling = .scaleProportionallyUpOrDown
        v.imageAlignment = .alignCenter
        v.isEditable = false
        v.isEnabled = true
        return v
    }

    func updateNSView(_ imageView: CrispMascotImageView, context: Context) {
        if path.isEmpty {
            context.coordinator.lastPath = ""
            context.coordinator.lastAnimateGIF = true
            context.coordinator.player?.stop()
            context.coordinator.player = nil
            imageView.image = nil
            return
        }
        let url = URL(fileURLWithPath: path)
        guard FileManager.default.isReadableFile(atPath: path) else {
            context.coordinator.lastPath = ""
            context.coordinator.lastAnimateGIF = true
            context.coordinator.player?.stop()
            context.coordinator.player = nil
            imageView.image = nil
            return
        }
        if path == context.coordinator.lastPath, imageView.image != nil,
           context.coordinator.lastAnimateGIF == animateGIF {
            return
        }
        context.coordinator.lastPath = path
        context.coordinator.lastAnimateGIF = animateGIF
        context.coordinator.player?.stop()
        let player = CustomMascotGIFPlayer()
        context.coordinator.player = player
        player.play(url: url, imageView: imageView, animated: animateGIF)
    }

    static func dismantleNSView(_ nsView: CrispMascotImageView, coordinator: Coordinator) {
        coordinator.player?.stop()
        coordinator.player = nil
        coordinator.lastPath = ""
    }
}
