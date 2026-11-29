import AVFoundation
import UIKit

/// A short synthesized tick. Ambient, so the mute switch and other audio win.
@MainActor
final class TickFeedback {
    static let shared = TickFeedback()

    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private let haptic = UIImpactFeedbackGenerator(style: .soft)
    private var quartzBuffer: AVAudioPCMBuffer?
    private var mechanicalBuffer: AVAudioPCMBuffer?
    private var started = false
    private var attached = false

    private init() {}

    func play(movement: SecondMovement, sound: Bool, haptics: Bool, beat: Int) {
        guard movement != .glide else { return }
        if sound {
            startIfNeeded()
            if let buffer = movement == .mechanical ? mechanicalBuffer : quartzBuffer {
                player.scheduleBuffer(buffer, completionHandler: nil)
            }
        }
        if haptics {
            let onTheSecond = movement == .quartz || beat % 8 == 0
            if onTheSecond {
                haptic.impactOccurred(intensity: movement == .mechanical ? 0.4 : 0.55)
                haptic.prepare()
            }
        }
    }

    func stop() {
        guard started else { return }
        player.stop()
        engine.pause()
        started = false
        try? AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])
    }

    private func startIfNeeded() {
        guard !started else {
            if !player.isPlaying { player.play() }
            return
        }
        guard let format = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 1) else { return }
        quartzBuffer = makeBuffer(frequency: 1_850, duration: 0.028, volume: 0.42, format: format)
        mechanicalBuffer = makeBuffer(frequency: 1_240, duration: 0.016, volume: 0.2, format: format)
        if !attached {
            engine.attach(player)
            engine.connect(player, to: engine.mainMixerNode, format: format)
            attached = true
        }
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
            try engine.start()
            player.play()
            started = true
            haptic.prepare()
        } catch {
            started = false
        }
    }

    private func makeBuffer(frequency: Double, duration: Double, volume: Double, format: AVAudioFormat) -> AVAudioPCMBuffer? {
        let frames = AVAudioFrameCount(duration * format.sampleRate)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames),
              let samples = buffer.floatChannelData?[0] else { return nil }
        buffer.frameLength = frames
        let rate = format.sampleRate
        for index in 0..<Int(frames) {
            let time = Double(index) / rate
            let envelope = exp(-time * 80)
            let tone = sin(2 * .pi * frequency * time)
            let click = index < 6 ? (1 - Double(index) / 6) * 0.35 : 0
            samples[index] = Float((tone * 0.75 + click) * envelope * volume)
        }
        return buffer
    }
}
