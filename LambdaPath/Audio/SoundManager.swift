import AVFoundation
import Foundation

/// Procedural audio synthesizer using AVAudioEngine (zero bundled audio assets required).
final class SoundManager {
    static let shared = SoundManager()

    var isMuted: Bool {
        get { UserDefaults.standard.bool(forKey: "LambdaPath.soundMuted") }
        set { UserDefaults.standard.set(newValue, forKey: "LambdaPath.soundMuted") }
    }

    private let engine = AVAudioEngine()
    private let playerNodes: [AVAudioPlayerNode]
    private var nextNodeIndex = 0
    private let audioFormat: AVAudioFormat
    private var isEngineConfigured = false

    private init() {
        self.audioFormat = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 1)!
        self.playerNodes = (0..<6).map { _ in AVAudioPlayerNode() }
        configureEngineIfNeeded()
    }

    private func configureEngineIfNeeded() {
        guard !isEngineConfigured else { return }

        #if os(iOS)
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
        try? session.setActive(true)
        #endif

        for node in playerNodes {
            engine.attach(node)
            engine.connect(node, to: engine.mainMixerNode, format: audioFormat)
        }

        engine.prepare()
        do {
            try engine.start()
            isEngineConfigured = true
        } catch {
            isEngineConfigured = false
        }
    }

    private func ensureRunning() -> Bool {
        guard !isMuted else { return false }
        if !isEngineConfigured {
            configureEngineIfNeeded()
        }
        if !engine.isRunning {
            try? engine.start()
        }
        return engine.isRunning
    }

    private func playTone(
        startFreq: Double,
        endFreq: Double,
        duration: Double,
        volume: Float = 0.22,
        harmonicMix: Double = 0.20
    ) {
        guard ensureRunning() else { return }

        let sampleRate = audioFormat.sampleRate
        let frameCount = AVAudioFrameCount(max(1, Int(sampleRate * duration)))
        guard let buffer = AVAudioPCMBuffer(pcmFormat: audioFormat, frameCapacity: frameCount),
              let channelData = buffer.floatChannelData?[0] else {
            return
        }
        buffer.frameLength = frameCount

        var phase: Double = 0.0
        for i in 0..<Int(frameCount) {
            let t = Double(i) / Double(frameCount)
            let freq = startFreq + (endFreq - startFreq) * t
            phase += (2.0 * Double.pi * freq) / sampleRate

            let attack = min(1.0, t * 28.0)
            let decay = pow(1.0 - t, 1.9)
            let env = attack * decay

            let fundamental = sin(phase)
            let overtone = sin(phase * 2.0) * harmonicMix
            channelData[i] = Float((fundamental + overtone) * env) * volume
        }

        let node = playerNodes[nextNodeIndex]
        nextNodeIndex = (nextNodeIndex + 1) % playerNodes.count
        node.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
        if !node.isPlaying {
            node.play()
        }
    }

    /// Subtle mechanical key tap for interactive chips and buttons.
    func playTap() {
        playTone(startFreq: 520, endFreq: 690, duration: 0.048, volume: 0.16, harmonicMix: 0.12)
    }

    /// Crisp rising chime when an answer or GHCi challenge succeeds.
    func playCorrect(combo: Int = 1) {
        let boost = 1.0 + Double(min(max(combo - 1, 0), 6)) * 0.055
        playTone(startFreq: 523.25 * boost, endFreq: 659.25 * boost, duration: 0.10, volume: 0.22)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.06) { [weak self] in
            self?.playTone(startFreq: 783.99 * boost, endFreq: 1046.5 * boost, duration: 0.16, volume: 0.24)
        }
    }

    /// Gentle muted low tone on a type error or wrong answer.
    func playWrong() {
        playTone(startFreq: 295, endFreq: 210, duration: 0.17, volume: 0.19, harmonicMix: 0.10)
    }

    /// Warm harmonic arpeggio when completing a lesson or unlocking a badge.
    func playVictory() {
        let notes: [Double] = [523.25, 659.25, 783.99, 1046.5]
        for (idx, freq) in notes.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(idx) * 0.085) { [weak self] in
                self?.playTone(startFreq: freq, endFreq: freq * 1.008, duration: 0.24, volume: 0.24)
            }
        }
    }

    /// Soft terminal eval tick when running an expression in Mini-GHCi.
    func playEval() {
        playTone(startFreq: 660, endFreq: 880, duration: 0.075, volume: 0.18, harmonicMix: 0.22)
    }
}
