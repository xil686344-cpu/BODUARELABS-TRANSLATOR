import SwiftUI
import TranslatorCore

/// Pannello pacchetti modello: per ogni lingua e motore mostra lo stato
/// (pronto offline / online / mancante), come installarlo e anteprima voce.
struct ModelPacksView: View {
    @ObservedObject var model: ConversationViewModel
    @State private var hint: String = ""
    @State private var previewLang: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Pacchetti modello").font(.title2.bold())
            Text("I pacchetti si installano una volta sola; dopo, tutto funziona offline.")
                .foregroundStyle(.secondary)

            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    packSection(title: "Riconoscimento vocale (ASR)", kind: .asr,
                                codes: model.languages.map { $0.code })
                    packSection(title: "Traduzione (coppie con l'ospite)", kind: .translation,
                                codes: translationCodes())
                    packSection(title: "Voci (TTS)", kind: .tts,
                                codes: model.languages.map { $0.code })
                }
            }

            if !hint.isEmpty {
                Text(hint)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .padding(8)
                    .background(.quaternary.opacity(0.35), in: RoundedRectangle(cornerRadius: 8))
            }

            HStack {
                Spacer()
                Button("Chiudi") { model.showModels = false }
                    .keyboardShortcut(.escape)
            }
        }
        .padding(24)
        .frame(minWidth: 560, minHeight: 520)
    }

    private func translationCodes() -> [String] {
        let g = model.guestLanguage.code
        return model.languages.map { $0.code }.filter { $0 != g }.map { "\(g)>\($0)" }
    }

    private func packSection(title: String, kind: PackKind, codes: [String]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title).font(.headline)
            ForEach(codes, id: \.self) { code in
                packRow(kind: kind, code: code)
            }
        }
    }

    @ViewBuilder
    private func packRow(kind: PackKind, code: String) -> some View {
        let st = status(kind: kind, code: code)
        HStack {
            statusDot(st.state)
            VStack(alignment: .leading, spacing: 2) {
                Text(label(kind: kind, code: code)).font(.body)
                Text(st.detail).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            if kind == .tts && st.state == .readyOnDevice {
                Button(previewLang == code ? "Ferma" : "Prova voce") {
                    if previewLang == code {
                        previewLang = ""
                        model.stopVoice()
                    } else {
                        previewLang = code
                        hint = ""
                        model.previewVoice(languageCode: code)
                    }
                }
            } else if st.state == .missing || st.state == .unsupportedOS {
                Button("Come installo") {
                    hint = model.store.installHint(kind, code)
                }
            }
        }
    }

    private func status(kind: PackKind, code: String) -> PackStatus {
        switch kind {
        case .asr: return model.store.checkASR(code)
        case .tts: return model.store.checkTTS(code)
        case .translation:
            let parts = code.split(separator: ">").map(String.init)
            guard parts.count == 2 else {
                return PackStatus(kind: kind, languageCode: code, state: .missing, detail: "Coppia non valida.")
            }
            return model.store.checkTranslation(parts[0], parts[1])
        }
    }

    private func label(kind: PackKind, code: String) -> String {
        switch kind {
        case .asr: return "Dettatura \(code)"
        case .tts: return "Voce \(code)"
        case .translation: return "Traduzione \(code.replacingOccurrences(of: ">", with: " → "))"
        }
    }

    private func statusDot(_ state: PackStatus.State) -> some View {
        let color: Color = {
            switch state {
            case .readyOnDevice: return .green
            case .readyOnline: return .orange
            case .missing: return .red
            case .unsupportedOS: return .gray
            }
        }()
        return Circle().fill(color).frame(width: 10, height: 10)
    }
}
