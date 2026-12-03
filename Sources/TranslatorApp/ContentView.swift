import SwiftUI
import TranslatorCore

struct ContentView: View {
    @StateObject private var model = ConversationViewModel()

    var body: some View {
        VStack(spacing: 18) {
            header
            languageControls
            conversation
            inputPanel
            footer
        }
        .padding(24)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("Translator")
                .font(.largeTitle.bold())
            Text("Traduzione conversazionale per hotel, ristoranti e accoglienza")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var languageControls: some View {
        HStack(spacing: 12) {
            languagePicker(title: "Lingua ospite", selection: $model.guestLanguage)

            Button(action: model.reverseLanguages) {
                Image(systemName: "arrow.left.arrow.right")
            }
            .help("Inverti la direzione della traduzione")

            languagePicker(title: "Lingua staff", selection: $model.staffLanguage)
        }
        .padding()
        .background(.quaternary.opacity(0.35), in: RoundedRectangle(cornerRadius: 12))
    }

    private func languagePicker(
        title: String,
        selection: Binding<Language>
    ) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(.caption).foregroundStyle(.secondary)
            Picker(title, selection: selection) {
                ForEach(model.languages) { language in
                    Text(language.name).tag(language)
                }
            }
            .labelsHidden()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var conversation: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 12) {
                    if model.turns.isEmpty {
                        ContentUnavailableView(
                            "La conversazione apparirà qui",
                            systemImage: "bubble.left.and.bubble.right",
                            description: Text("Traduci una risposta scritta o avvia un turno vocale.")
                        )
                        .padding(.top, 40)
                    }

                    ForEach(model.turns) { turn in
                        VStack(alignment: .leading, spacing: 8) {
                            Text(turn.speaker == .guest ? "Ospite" : "Staff")
                                .font(.caption.bold())
                                .foregroundStyle(.secondary)
                            Text(turn.originalText)
                                .font(.body)
                            Divider()
                            Text(turn.translatedText)
                                .font(.body.weight(.medium))
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(.quaternary.opacity(0.4), in: RoundedRectangle(cornerRadius: 12))
                        .id(turn.id)
                    }
                }
            }
            .onChange(of: model.turns.count) { _, _ in
                guard let last = model.turns.last else { return }
                withAnimation {
                    proxy.scrollTo(last.id, anchor: .bottom)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var inputPanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Testo o trascrizione").font(.headline)
                if model.isListening {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(.red)
                            .frame(width: 10, height: 10)
                            .opacity(model.micLevel > 0.05 ? 1.0 : 0.4)
                        ProgressView(value: model.micLevel)
                            .frame(width: 90)
                        Text("in ascolto…").font(.caption).foregroundStyle(.secondary)
                    }
                }
            }

            TextEditor(text: $model.inputText)
                .font(.body)
                .frame(minHeight: 85, maxHeight: 120)
                .overlay {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(.quaternary, lineWidth: 1)
                }

            HStack {
                Button("Traduci come ospite") {
                    Task { await model.translateGuestText() }
                }
                .keyboardShortcut(.return, modifiers: [.command])

                Button("Traduci come staff") {
                    Task { await model.translateStaffText() }
                }

                Button {
                    model.startGuestListening()
                } label: {
                    Label(model.isListening ? "Ferma ascolto" : "Ascolta ospite", systemImage: "mic")
                }

                Button {
                    model.speakLatestTranslation()
                } label: {
                    Label(model.isSpeaking ? "Ferma voce" : "Riproduci traduzione", systemImage: "speaker.wave.2")
                }

                Spacer()

                Button("Cancella") {
                    model.clearConversation()
                }
            }
        }
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "lock.shield")
                Text(model.status)
                    .lineLimit(2)
                Spacer()
                Button("Modelli") { model.showModels = true }
            }
            HStack {
                Image(systemName: model.offlineOnly ? "wifi.slash" : "cpu")
                Text(model.engineLine)
                    .lineLimit(1)
            }
            .onAppear { model.refreshEngineLine() }
        }
        .font(.callout)
        .foregroundStyle(.secondary)
        .sheet(isPresented: $model.showModels) {
            ModelPacksView(model: model)
        }
    }
}
