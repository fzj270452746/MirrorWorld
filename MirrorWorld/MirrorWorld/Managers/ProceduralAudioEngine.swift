import AVFoundation
import Foundation

final class ProceduralAudioEngine {
    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private var soundEnabled = true
    private var musicEnabled = true
    private var isPrepared = false
    private var isPlayerAttached = false
    private var activeFormat: AVAudioFormat?

    init() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleRouteChange),
            name: AVAudioSession.routeChangeNotification,
            object: AVAudioSession.sharedInstance()
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleInterruption),
            name: AVAudioSession.interruptionNotification,
            object: AVAudioSession.sharedInstance()
        )
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    func setSoundEnabled(_ enabled: Bool) {
        soundEnabled = enabled
    }

    func setMusicEnabled(_ enabled: Bool) {
        musicEnabled = enabled
        if enabled { startAmbient() } else { stopAmbient() }
    }

    func startAmbient() {
        guard musicEnabled else { return }
        guard let format = prepare() else { return }
        guard !player.isPlaying else { return }
        guard let buffer = makeToneBuffer(frequency: 110, duration: 2.4, volume: 0.025, format: format) else { return }
        player.scheduleBuffer(buffer, at: nil, options: .loops)
        player.play()
    }

    func stopAmbient() {
        player.stop()
    }

    @objc private func handleRouteChange() {
        isPrepared = false
        activeFormat = nil
        if musicEnabled {
            startAmbient()
        }
    }

    @objc private func handleInterruption(_ notification: Notification) {
        guard let userInfo = notification.userInfo,
              let rawType = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: rawType) else { return }
        if type == .began {
            player.pause()
            return
        }
        guard let rawOptions = userInfo[AVAudioSessionInterruptionOptionKey] as? UInt,
              AVAudioSession.InterruptionOptions(rawValue: rawOptions).contains(.shouldResume),
              musicEnabled else { return }
        isPrepared = false
        activeFormat = nil
        startAmbient()
    }

    func play(event: GameEvent) {
        guard soundEnabled else { return }
        switch event {
        case .tileMoved, .tilePushed: playTone(frequency: 260, duration: 0.08, volume: 0.12)
        case .tileTeleported: playTone(frequency: 520, duration: 0.2, volume: 0.16)
        case .mirrorQueued: playTone(frequency: 720, duration: 0.14, volume: 0.11)
        case .mirrorRuleChanged: playTone(frequency: 880, duration: 0.18, volume: 0.1)
        case .tileBroken, .levelFailed: playTone(frequency: 90, duration: 0.24, volume: 0.18)
        case .levelCompleted: playChord()
        default: break
        }
    }

    @discardableResult
    private func prepare() -> AVAudioFormat? {
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)

        let mixerFormat = engine.mainMixerNode.outputFormat(forBus: 0)
        guard mixerFormat.sampleRate > 0, mixerFormat.channelCount > 0 else {
            isPrepared = false
            activeFormat = nil
            return nil
        }

        let needsRebuild = !isPrepared || !engine.isRunning || !sameFormat(activeFormat, mixerFormat)
        if needsRebuild {
            player.stop()
            if isPlayerAttached {
                engine.disconnectNodeOutput(player)
            } else {
                engine.attach(player)
                isPlayerAttached = true
            }
            engine.connect(player, to: engine.mainMixerNode, format: nil)
            do {
                try engine.start()
            } catch {
                isPrepared = false
                activeFormat = nil
                return nil
            }
        }

        let playerFormat = player.outputFormat(forBus: 0)
        guard playerFormat.sampleRate > 0, playerFormat.channelCount > 0 else {
            isPrepared = false
            activeFormat = nil
            return nil
        }
        isPrepared = true
        activeFormat = playerFormat
        return playerFormat
    }

    private func playTone(frequency: Double, duration: Double, volume: Float) {
        guard let format = prepare(), let buffer = makeToneBuffer(
            frequency: frequency,
            duration: duration,
            volume: volume,
            format: format
        ) else { return }
        player.scheduleBuffer(buffer, at: nil, options: [])
        if !player.isPlaying { player.play() }
    }

    private func playChord() {
        guard let format = prepare() else { return }
        [440.0, 554.37, 659.25].enumerated().forEach { index, frequency in
            guard let buffer = makeToneBuffer(
                frequency: frequency,
                duration: 0.42,
                volume: 0.1,
                format: format
            ) else { return }
            player.scheduleBuffer(buffer, at: nil, options: index == 0 ? [] : [])
        }
        if !player.isPlaying { player.play() }
    }

    private func makeToneBuffer(
        frequency: Double,
        duration: Double,
        volume: Float,
        format: AVAudioFormat
    ) -> AVAudioPCMBuffer? {
        let sampleRate = format.sampleRate
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount),
              let channelData = buffer.floatChannelData else { return nil }
        buffer.frameLength = frameCount
        for frame in 0..<Int(frameCount) {
            let progress = Double(frame) / Double(frameCount)
            let envelope = min(1, progress * 18) * min(1, (1 - progress) * 22)
            let sample = Float(sin(2 * .pi * frequency * Double(frame) / sampleRate) * envelope) * volume
            for channelIndex in 0..<Int(format.channelCount) {
                channelData[channelIndex][frame] = sample
            }
        }
        return buffer
    }

    private func sameFormat(_ left: AVAudioFormat?, _ right: AVAudioFormat) -> Bool {
        guard let left else { return false }
        return left.sampleRate == right.sampleRate && left.channelCount == right.channelCount
    }
}
