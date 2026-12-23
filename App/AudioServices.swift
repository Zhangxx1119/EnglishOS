import Foundation
import AVFoundation
import AppKit

struct AudioState: Equatable {
    var isPlaying = false
    var currentTime: Double = 0
    var duration: Double = 0
    var activeToken: String? = nil
    var rate: Float = 1.0
}

@MainActor
final class AudioPlayerService: NSObject, AVAudioPlayerDelegate {
    private var player: AVAudioPlayer?
    private var timer: Timer?
    private var completion: (() -> Void)?
    var onState: ((AudioState) -> Void)?
    private(set) var state = AudioState()

    func play(url: URL, token: String, rate: Float, completion: (() -> Void)? = nil) throws {
        stop()
        let p = try AVAudioPlayer(contentsOf: url)
        p.enableRate = true
        p.rate = rate
        p.delegate = self
        guard p.prepareToPlay(), p.play() else {
            throw NSError(domain: "EnglishOS.Audio", code: 1, userInfo: [NSLocalizedDescriptionKey: "音频无法播放"])
        }
        player = p
        self.completion = completion
        state = AudioState(isPlaying: true, currentTime: 0, duration: p.duration, activeToken: token, rate: rate)
        onState?(state)
        startTimer()
    }

    func pause() {
        guard let player, player.isPlaying else { return }
        player.pause()
        timer?.invalidate()
        state.isPlaying = false
        state.currentTime = player.currentTime
        onState?(state)
    }

    func resume() {
        guard let player, !player.isPlaying else { return }
        player.play()
        state.isPlaying = true
        onState?(state)
        startTimer()
    }

    func setRate(_ rate: Float) {
        player?.rate = rate
        state.rate = rate
        onState?(state)
    }

    func stop() {
        stopSilently()
        var newState = state
        newState.isPlaying = false
        newState.currentTime = 0
        newState.activeToken = nil
        state = newState
        onState?(state)
    }

    private func stopSilently() {
        timer?.invalidate()
        timer = nil
        player?.stop()
        player?.delegate = nil
        player = nil
        completion = nil
    }

    private func startTimer() {
        timer?.invalidate()
        let t = Timer(timeInterval: 0.06, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    private func tick() {
        guard let player else { return }
        state.currentTime = player.currentTime
        state.duration = max(player.duration, 0.01)
        onState?(state)
    }

    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor in
            guard self.player === player else { return }
            self.timer?.invalidate()
            self.state.isPlaying = false
            self.state.currentTime = self.state.duration
            let cb = self.completion
            self.completion = nil
            self.onState?(self.state)
            if flag { cb?() }
        }
    }

    nonisolated func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        Task { @MainActor in
            guard self.player === player else { return }
            self.stop()
        }
    }
}

@MainActor
final class RecordingService: NSObject, AVAudioRecorderDelegate, AVAudioPlayerDelegate {
    private var recorder: AVAudioRecorder?
    private var player: AVAudioPlayer?
    private var timer: Timer?
    private var startedAt: Date?
    private var durationLimit: TimeInterval?
    private(set) var isRecording = false
    private(set) var elapsed: Double = 0
    private(set) var peakPower: Float = -160
    private(set) var detectedSignal = false
    private(set) var currentURL: URL?
    private(set) var isPlayingBack = false
    var onChange: (() -> Void)?
    var onRecordingFailure: ((URL) -> Void)?

    static var microphoneAuthorization: AVAuthorizationStatus {
        AVCaptureDevice.authorizationStatus(for: .audio)
    }

    static func requestMicrophoneAccess() async -> Bool {
        await withCheckedContinuation { continuation in
            AVCaptureDevice.requestAccess(for: .audio) { granted in
                continuation.resume(returning: granted)
            }
        }
    }

    func start(in directory: URL, maximumDuration: TimeInterval? = nil) throws -> URL {
        stopPlayback()
        stopRecorder(keepFile: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let url = directory.appendingPathComponent("rec-\(UUID().uuidString.prefix(8)).m4a")
        let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 44100,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        var started = false
        defer { if !started { try? FileManager.default.removeItem(at: url) } }
        let rec = try AVAudioRecorder(url: url, settings: settings)
        rec.isMeteringEnabled = true
        rec.delegate = self
        guard rec.prepareToRecord(), maximumDuration.map({ rec.record(forDuration: $0) }) ?? rec.record() else {
            throw NSError(domain: "EnglishOS.Recording", code: 1, userInfo: [NSLocalizedDescriptionKey: "无法开始录音，请检查输入设备"])
        }
        started = true
        recorder = rec
        startedAt = Date()
        durationLimit = maximumDuration
        currentURL = url
        detectedSignal = false
        peakPower = -160
        elapsed = 0
        isRecording = true
        let t = Timer(timeInterval: 0.1, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick() }
        }
        RunLoop.main.add(t, forMode: .common)
        timer = t
        onChange?()
        return url
    }

    private func tick() {
        guard let rec = recorder, isRecording else { return }
        updateElapsed()
        guard rec.isRecording else {
            if let limit = durationLimit, elapsed >= limit - 0.25 { stopRecorder(keepFile: true) }
            else { failRecording(rec) }
            return
        }
        rec.updateMeters()
        let power = rec.averagePower(forChannel: 0)
        peakPower = max(peakPower, power)
        if power > -42 { detectedSignal = true }
        onChange?()
    }

    private func updateElapsed() {
        guard let startedAt else { return }
        elapsed = min(max(0, Date().timeIntervalSince(startedAt)), durationLimit ?? .infinity)
    }

    @discardableResult
    func stop() -> URL? {
        guard isRecording else { return currentURL }
        stopRecorder(keepFile: true)
        return currentURL
    }

    private func stopRecorder(keepFile: Bool) {
        timer?.invalidate()
        timer = nil
        updateElapsed()
        startedAt = nil
        durationLimit = nil
        if let rec = recorder {
            recorder = nil
            rec.delegate = nil
            rec.stop()
            if !keepFile { try? FileManager.default.removeItem(at: rec.url) }
        }
        isRecording = false
        onChange?()
    }

    private func failRecording(_ rec: AVAudioRecorder) {
        let url = rec.url
        currentURL = nil
        stopRecorder(keepFile: false)
        onRecordingFailure?(url)
    }

    func play(url: URL) throws {
        stopPlayback()
        let p = try AVAudioPlayer(contentsOf: url)
        p.delegate = self
        guard p.prepareToPlay(), p.play() else {
            throw NSError(domain: "EnglishOS.Recording", code: 2, userInfo: [NSLocalizedDescriptionKey: "录音无法回听"])
        }
        player = p
        isPlayingBack = true
        onChange?()
    }

    func stopPlayback() {
        player?.stop()
        player?.delegate = nil
        player = nil
        if isPlayingBack { isPlayingBack = false; onChange?() }
    }

    func discard() {
        stopPlayback()
        stopRecorder(keepFile: false)
        if let url = currentURL { try? FileManager.default.removeItem(at: url) }
        currentURL = nil
        elapsed = 0
        detectedSignal = false
        peakPower = -160
        onChange?()
    }

    func clearSavedCurrentAfterLeave() {
        stopPlayback()
        stopRecorder(keepFile: false)
        if let url = currentURL { try? FileManager.default.removeItem(at: url) }
        currentURL = nil
        elapsed = 0
        onChange?()
    }

    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        Task { @MainActor in
            guard self.player === player else { return }
            self.stopPlayback()
        }
    }

    nonisolated func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        Task { @MainActor in
            guard self.player === player else { return }
            self.stopPlayback()
        }
    }

    nonisolated func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        Task { @MainActor in
            guard self.recorder === recorder else { return }
            if flag { self.stopRecorder(keepFile: true) } else { self.failRecording(recorder) }
        }
    }

    nonisolated func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: Error?) {
        Task { @MainActor in
            guard self.recorder === recorder else { return }
            self.failRecording(recorder)
        }
    }
}

@MainActor
final class SpeechService: NSObject, AVSpeechSynthesizerDelegate {
    private let synthesizer = AVSpeechSynthesizer()
    var onStart: (() -> Void)?
    var onFinish: (() -> Void)?

    override init() {
        super.init()
        synthesizer.delegate = self
    }

    var isSpeaking: Bool { synthesizer.isSpeaking }

    func speak(_ text: String, rate: Float = 0.46) {
        stop()
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = rate
        synthesizer.speak(utterance)
    }

    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        Task { @MainActor in self.onStart?() }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        Task { @MainActor in self.onFinish?() }
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        Task { @MainActor in self.onFinish?() }
    }
}
