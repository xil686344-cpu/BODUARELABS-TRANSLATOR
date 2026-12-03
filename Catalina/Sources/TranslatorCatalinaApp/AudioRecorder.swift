import Foundation
import AVFoundation
import TranslatorCoreCatalina

/// Registra il microfono in WAV 16 kHz mono 16-bit (formato che whisper.cpp
/// digerisce direttamente). Include misuratore RMS, stop su silenzio e durata massima.
final class AudioRecorder {

    var onLevel: ((Float) -> Void)?

    /// Chiamato sul main thread quando scatta lo stop automatico
    /// (silenzio o durata massima): il chiamante finalizza il turno.
    var onAutoStop: (() -> Void)?

    private var engine: AVAudioEngine?
    private var audioFile: AVAudioFile?
    private var converter: AVAudioConverter?
    private var outURL: URL?
    private var lastVoiceDate = Date()
    private var sawSpeech = false
    private var startDate = Date()
    private var stopped = false

    private let silenceLimit: TimeInterval = 3.0
    private let maxDuration: TimeInterval = 60.0
    private let voiceThreshold: Float = 0.02

    /// Avvia la registrazione, restituisce il file di destinazione.
    /// Lancia `TranslatorError` se microfono o audio non disponibili.
    func start() throws -> URL {
        stop(deleteFile: true)
        stopped = false
        let perm = AudioRecorder.microphonePermission()
        guard perm else { throw TranslatorError.speechPermissionDenied }
        let engine = AVAudioEngine()
        let input = engine.inputNode
        let hwFormat = input.outputFormat(forBus: 0)
        guard hwFormat.sampleRate > 0, hwFormat.channelCount > 0 else {
            throw TranslatorError.audioEngineFailed("nessun ingresso microfono.")
        }
        guard let outFormat = AVAudioFormat(commonFormat: .pcmFormatInt16,
                                            sampleRate: 16000, channels: 1, interleaved: false) else {
            throw TranslatorError.audioEngineFailed("formato WAV non supportato.")
        }
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("translator-turn-\(Int(Date().timeIntervalSince1970)).wav")
        try? FileManager.default.removeItem(at: url)
        let file = try AVAudioFile(forWriting: url, settings: outFormat.settings)
        let conv = AVAudioConverter(from: hwFormat, to: outFormat)
        guard conv != nil else { throw TranslatorError.audioEngineFailed("conversione 16 kHz fallita.") }
        audioFile = file
        converter = conv
        outURL = url
        startDate = Date()
        sawSpeech = false
        lastVoiceDate = Date()
        input.installTap(onBus: 0, bufferSize: 4096, format: hwFormat) { [weak self] buffer, _ in
            self?.handle(buffer: buffer)
        }
        engine.prepare()
        do {
            try engine.start()
        } catch {
            stop(deleteFile: true)
            throw TranslatorError.audioEngineFailed(error.localizedDescription)
        }
        self.engine = engine
        return url
    }

    /// Ferma e restituisce il WAV (o nil se niente registrato).
    func stop(deleteFile: Bool = false) -> URL? {
        stopped = true
        if let engine = engine {
            if engine.isRunning { engine.stop() }
            engine.inputNode.removeTap(onBus: 0)
        }
        engine = nil
        audioFile = nil
        converter = nil
        let url = outURL
        outURL = nil
        if deleteFile, let url = url {
            try? FileManager.default.removeItem(at: url)
            return nil
        }
        return url
    }

    private func handle(buffer: AVAudioPCMBuffer) {
        guard !stopped else { return }
        autoreleasepool {
            let level = AudioRecorder.rms(of: buffer)
            let now = Date()
            if level > voiceThreshold {
                sawSpeech = true
                lastVoiceDate = now
            }
            DispatchQueue.main.async { [weak self] in self?.onLevel?(min(1.0, level * 4.0)) }
            if let conv = converter, let file = audioFile {
                let outCap = AVAudioFrameCount(Double(buffer.frameLength) * 16000.0 / buffer.format.sampleRate + 16)
                guard let outBuf = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: outCap) else { return }
                var err: NSError?
                conv.convert(to: outBuf, error: &err) { _, outStatus in
                    outStatus.pointee = .haveData
                    return buffer
                }
                if err == nil, outBuf.frameLength > 0 {
                    try? file.write(from: outBuf)
                }
            }
            if sawSpeech && now.timeIntervalSince(lastVoiceDate) > silenceLimit {
                DispatchQueue.main.async { [weak self] in self?.onAutoStop?() }
            } else if now.timeIntervalSince(startDate) > maxDuration {
                DispatchQueue.main.async { [weak self] in self?.onAutoStop?() }
            }
        }
    }

    /// Permesso microfono sincrono con attesa breve (Catalina: nessun await).
    static func microphonePermission() -> Bool {
        switch AVCaptureDevice.authorizationStatus(for: .audio) {
        case .authorized:
            return true
        case .notDetermined:
            let sem = DispatchSemaphore(value: 0)
            var granted = false
            AVCaptureDevice.requestAccess(for: .audio) { ok in
                granted = ok
                sem.signal()
            }
            _ = sem.wait(timeout: .now() + 30)
            return granted
        default:
            return false
        }
    }

    /// RMS 0...~1. Funzione pura, coperta da test.
    static func rms(of buffer: AVAudioPCMBuffer) -> Float {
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
