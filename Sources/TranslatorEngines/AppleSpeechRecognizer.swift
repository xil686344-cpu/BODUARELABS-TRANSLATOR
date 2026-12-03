import Foundation
import AVFoundation
import Speech
import TranslatorCore

/// Riconoscimento vocale reale via Speech framework.
/// Usa il riconoscimento on-device quando il sistema lo supporta per la lingua
/// (nessuna rete), altrimenti online con avviso esplicito. Include misuratore
/// di livello (rumore), stop automatico dopo silenzio e durata massima.
public final class AppleSpeechRecognizer: NSObject, LocalSpeechRecognizer {

    /// Livello microfono 0...1, chiamato sul main thread. Serve per il meter
    /// e per capire se c'è troppo rumore o silenzio.
    public var levelHandler: ((Float) -> Void)?

    private var audioEngine: AVAudioEngine?
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    private var continuation: AsyncThrowingStream<RecognitionEvent, Error>.Continuation?
    private var lastVoiceDate = Date()
    private var sawSpeech = false
    private var startDate = Date()
    private var finished = false

    private let silenceLimit: TimeInterval = 3.0
    private let maxDuration: TimeInterval = 45.0
    private let voiceThreshold: Float = 0.02

    public override init() { super.init() }

    public static func requestPermissions() async -> Bool {
        let speechOK = await withCheckedContinuation { (c: CheckedContinuation<Bool, Never>) in
            SFSpeechRecognizer.requestAuthorization { st in c.resume(returning: st == .authorized) }
        }
        guard speechOK else { return false }
        let micOK = await withCheckedContinuation { (c: CheckedContinuation<Bool, Never>) in
            AVCaptureDevice.requestAccess(for: .audio) { ok in c.resume(returning: ok) }
        }
        return micOK
    }

    /// Vero se questa lingua può essere riconosciuta senza rete.
    public static func isOnDeviceAvailable(languageCode: String) -> Bool {
        guard let rec = SFSpeechRecognizer(locale: Locale(identifier: languageCode)) else { return false }
        return rec.supportsOnDeviceRecognition
    }

    public func start(languageCode: String) async throws -> AsyncThrowingStream<RecognitionEvent, Error> {
        stop()
        finished = false
        guard await Self.requestPermissions() else { throw TranslatorError.speechPermissionDenied }
        let locale = Locale(identifier: languageCode)
        guard let recognizer = SFSpeechRecognizer(locale: locale), recognizer.isAvailable else {
            throw TranslatorError.speechEngineUnavailable
        }
        let req = SFSpeechAudioBufferRecognitionRequest()
        req.shouldReportPartialResults = true
        if recognizer.supportsOnDeviceRecognition {
            req.requiresOnDeviceRecognition = true
        }
        let engine = AVAudioEngine()
        let input = engine.inputNode
        let format = input.outputFormat(forBus: 0)
        guard format.sampleRate > 0, format.channelCount > 0 else {
            throw TranslatorError.audioEngineFailed("nessun ingresso microfono.")
        }
        request = req
        startDate = Date()
        sawSpeech = false
        lastVoiceDate = Date()
        let (stream, cont) = AsyncThrowingStream<RecognitionEvent, Error>.makeStream()
        continuation = cont
        input.installTap(onBus: 0, bufferSize: 2048, format: format) { [weak self] buffer, _ in
            guard let self else { return }
            req.append(buffer)
            let level = Self.rms(of: buffer)
            let now = Date()
            if level > self.voiceThreshold {
                self.sawSpeech = true
                self.lastVoiceDate = now
            }
            DispatchQueue.main.async { self.levelHandler?(min(1.0, level * 4.0)) }
            if self.sawSpeech && now.timeIntervalSince(self.lastVoiceDate) > self.silenceLimit {
                self.finish()
            } else if now.timeIntervalSince(self.startDate) > self.maxDuration {
                self.finish()
            }
        }
        engine.prepare()
        do {
            try engine.start()
        } catch {
            finish()
            throw TranslatorError.audioEngineFailed(error.localizedDescription)
        }
        audioEngine = engine
        task = recognizer.recognitionTask(with: req) { [weak self] result, error in
            guard let self else { return }
            if let result {
                let text = result.bestTranscription.formattedString
                self.continuation?.yield(result.isFinal ? .final(text) : .partial(text))
                if result.isFinal { self.finish() }
            } else if error != nil {
                self.finish()
            }
        }
        return stream
    }

    public func stop() async {
        task?.cancel()
        task = nil
        finish()
    }

    private func finish() {
        guard !finished else { return }
        finished = true
        if let engine = audioEngine, engine.isRunning {
            engine.stop()
            engine.inputNode.removeTap(onBus: 0)
        }
        audioEngine = nil
        request?.endAudio()
        request = nil
        continuation?.finish()
        continuation = nil
    }

    /// RMS 0...~1 di un buffer audio. Funzione pura, coperta da test.
    public static func rms(of buffer: AVAudioPCMBuffer) -> Float {
        guard let ch = buffer.floatChannelData else { return 0 }
        let n = Int(buffer.frameLength)
        guard n > 0 else { return 0 }
        var sum: Float = 0
        for i in 0 ..< n {
            let v = ch[0][i]
            sum += v * v
        }
        return (sum / Float(n)).squareRoot()
    }
}
