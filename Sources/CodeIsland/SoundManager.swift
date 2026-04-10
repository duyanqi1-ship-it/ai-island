import AppKit

/// Sound pack: a named set of event→WAV mappings
struct SoundPack {
    let id: String
    let name: String
    let basePath: String?

    /// Maps canonical event sound names to file stems
    /// "classic" uses "8bit_*", "minimal" maps to quieter variants (same files, lower volume multiplier)
    static let classic = SoundPack(id: "classic", name: "Classic 8-bit", basePath: nil)
    static let minimal = SoundPack(id: "minimal", name: "Minimal", basePath: nil)

    static let builtIn: [SoundPack] = [.classic, .minimal]

    var volumeMultiplier: Float {
        id == "minimal" ? 0.4 : 1.0
    }
}

/// Plays 8-bit sound effects in response to hook events
@MainActor
class SoundManager {
    static let shared = SoundManager()

    private let defaults = UserDefaults.standard

    /// Map event names to 8-bit WAV file names (without extension)
    static let eventSounds: [(event: String, sound: String, key: String, label: String)] = [
        ("SessionStart",      "8bit_start",    SettingsKey.soundSessionStart,   "会话开始"),
        ("Stop",              "8bit_complete",  SettingsKey.soundTaskComplete,   "任务完成"),
        ("PostToolUseFailure","8bit_error",     SettingsKey.soundTaskError,      "任务错误"),
        ("PermissionRequest", "8bit_approval",  SettingsKey.soundApprovalNeeded, "需要审批"),
        ("UserPromptSubmit",  "8bit_submit",    SettingsKey.soundPromptSubmit,   "任务确认"),
    ]

    private var soundCache: [String: NSSound] = [:]

    var currentPack: SoundPack {
        let packId = defaults.string(forKey: SettingsKey.soundPack) ?? "classic"
        return SoundPack.builtIn.first(where: { $0.id == packId }) ?? .classic
    }

    private init() {
        for entry in Self.eventSounds {
            if let sound = loadSound(entry.sound) {
                soundCache[entry.sound] = sound
            }
        }
    }

    /// Called from AppState.handleEvent() to trigger appropriate sounds
    func handleEvent(_ eventName: String) {
        guard defaults.bool(forKey: SettingsKey.soundEnabled) else { return }
        guard let entry = Self.eventSounds.first(where: { $0.event == eventName }) else { return }
        guard defaults.bool(forKey: entry.key) else { return }
        play(entry.sound)
    }

    /// Play boot sound on app launch
    func playBoot() {
        guard defaults.bool(forKey: SettingsKey.soundEnabled) else { return }
        guard defaults.bool(forKey: SettingsKey.soundBoot) else { return }
        play("8bit_boot")
    }

    /// Preview a specific sound (used by settings UI play buttons)
    func preview(_ soundName: String) {
        play(soundName)
    }

    /// Preview a custom sound file by path (used by settings UI)
    func previewCustom(_ path: String) {
        guard let sound = NSSound(contentsOfFile: path, byReference: false) else {
            NSSound.beep()
            return
        }
        if sound.isPlaying { sound.stop() }
        let volume = defaults.integer(forKey: SettingsKey.soundVolume)
        sound.volume = Float(volume) / 100.0 * currentPack.volumeMultiplier
        sound.play()
    }

    /// Play a named WAV with volume control.
    /// Priority: per-event custom override → pack sound → bundle fallback
    private func play(_ name: String) {
        let sound: NSSound? = loadCustomSound(name) ?? loadPackSound(name) ?? soundCache[name] ?? loadSound(name)
        guard let sound else {
            NSSound.beep()
            return
        }
        if sound.isPlaying { sound.stop() }
        let volume = defaults.integer(forKey: SettingsKey.soundVolume)
        sound.volume = Float(volume) / 100.0 * currentPack.volumeMultiplier
        sound.play()
    }

    /// Load a custom sound from user-specified path (per-event override)
    private func loadCustomSound(_ name: String) -> NSSound? {
        guard let path = defaults.string(forKey: SettingsKey.soundCustomPath(name)),
              !path.isEmpty,
              FileManager.default.fileExists(atPath: path) else { return nil }
        return NSSound(contentsOfFile: path, byReference: false)
    }

    /// Load from a custom sound pack folder (pack.json + WAV files)
    private func loadPackSound(_ name: String) -> NSSound? {
        guard let basePath = currentPack.basePath else { return nil }
        let url = URL(fileURLWithPath: basePath).appendingPathComponent("\(name).wav")
        guard FileManager.default.fileExists(atPath: url.path) else { return nil }
        return NSSound(contentsOf: url, byReference: false)
    }

    /// Load a WAV from the SPM resource bundle
    private func loadSound(_ name: String) -> NSSound? {
        if let url = Bundle.appModule.url(forResource: name, withExtension: "wav", subdirectory: "Resources") {
            return NSSound(contentsOf: url, byReference: false)
        }
        if let url = Bundle.appModule.url(forResource: name, withExtension: "wav") {
            return NSSound(contentsOf: url, byReference: false)
        }
        return nil
    }
}
