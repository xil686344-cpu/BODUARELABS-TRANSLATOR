import AppKit
import TranslatorCoreCatalina

/// Finestra principale costruita da codice (niente storyboard/xib):
/// selettori lingua, log conversazione, pannello input, barra di stato.
final class MainWindowController: NSWindowController {

    private let controller: ConversationController
    private let languages = Language.initial

    private var guestPopup: NSPopUpButton!
    private var staffPopup: NSPopUpButton!
    private var conversationView: NSTextView!
    private var inputView: NSTextView!
    private var statusLabel: NSTextField!
    private var engineLabel: NSTextField!
    private var listenBtn: NSButton!
    private var levelBar: NSProgressIndicator!

    init(controller: ConversationController) {
        self.controller = controller
        let win = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 920, height: 700),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        win.title = "Translator — Catalina"
        win.center()
        super.init(window: win)
        buildUI()
        controller.onUpdate = { [weak self] in self?.refresh() }
        controller.onTranscript = { [weak self] text in
            self?.inputView.string = text
            self?.refresh()
        }
        controller.onLevel = { [weak self] lvl in
            self?.levelBar.doubleValue = Double(lvl)
        }
        refresh()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) non supportato")
    }

    // MARK: - UI

    private func buildUI() {
        guard let content = window?.contentView else { return }

        let stack = NSStackView()
        stack.orientation = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        content.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -20),
            stack.topAnchor.constraint(equalTo: content.topAnchor, constant: 16),
            stack.bottomAnchor.constraint(equalTo: content.bottomAnchor, constant: -16)
        ])

        let title = NSTextField(labelWithString: "Translator")
        title.font = NSFont.boldSystemFont(ofSize: 26)
        let sub = NSTextField(labelWithString: "Traduzione conversazionale per hotel, ristoranti e accoglienza (Catalina)")
        sub.textColor = .secondaryLabelColor
        stack.addArrangedSubview(title)
        stack.addArrangedSubview(sub)
        stack.addArrangedSubview(languageRow())
        stack.addArrangedSubview(conversationScroll())
        stack.addArrangedSubview(inputPanel())
        stack.addArrangedSubview(footer())
    }

    private func languageRow() -> NSView {
        let row = NSStackView()
        row.orientation = .horizontal
        row.spacing = 8
        row.alignment = .centerY

        guestPopup = NSPopUpButton()
        guestPopup.addItems(withTitles: languages.map { $0.name })
        guestPopup.selectItem(at: 0)
        guestPopup.target = self
        guestPopup.action = #selector(guestChanged(_:))

        staffPopup = NSPopUpButton()
        staffPopup.addItems(withTitles: languages.map { $0.name })
        staffPopup.selectItem(at: 1)
        staffPopup.target = self
        staffPopup.action = #selector(staffChanged(_:))

        let rev = NSButton(title: "⇄", target: self, action: #selector(reversePressed))
        rev.bezelStyle = .rounded
        rev.toolTip = "Inverti la direzione della traduzione"

        row.addArrangedSubview(NSTextField(labelWithString: "Lingua ospite:"))
        row.addArrangedSubview(guestPopup)
        row.addArrangedSubview(rev)
        row.addArrangedSubview(NSTextField(labelWithString: "Lingua staff:"))
        row.addArrangedSubview(staffPopup)
        return row
    }

    private func conversationScroll() -> NSScrollView {
        conversationView = NSTextView()
        conversationView.isEditable = false
        conversationView.isRichText = true
        conversationView.font = NSFont.systemFont(ofSize: 13)
        let scroll = NSScrollView()
        scroll.documentView = conversationView
        scroll.hasVerticalScroller = true
        scroll.borderType = .bezelBorder
        scroll.heightAnchor.constraint(greaterThanOrEqualToConstant: 220).isActive = true
        return scroll
    }

    private func inputPanel() -> NSView {
        let box = NSStackView()
        box.orientation = .vertical
        box.spacing = 8

        let head = NSTextField(labelWithString: "Testo o trascrizione")
        head.font = NSFont.boldSystemFont(ofSize: 13)
        box.addArrangedSubview(head)

        inputView = NSTextView()
        inputView.isRichText = false
        inputView.font = NSFont.systemFont(ofSize: 13)
        let scroll = NSScrollView()
        scroll.documentView = inputView
        scroll.hasVerticalScroller = true
        scroll.borderType = .bezelBorder
        scroll.heightAnchor.constraint(equalToConstant: 90).isActive = true
        box.addArrangedSubview(scroll)

        let row = NSStackView()
        row.orientation = .horizontal
        row.spacing = 8

        let guestBtn = NSButton(title: "Traduci come ospite", target: self, action: #selector(translateGuest))
        guestBtn.bezelStyle = .rounded
        guestBtn.keyEquivalent = "\r"
        guestBtn.keyEquivalentModifierMask = .command

        let staffBtn = NSButton(title: "Traduci come staff", target: self, action: #selector(translateStaff))
        staffBtn.bezelStyle = .rounded

        listenBtn = NSButton(title: "Ascolta ospite", target: self, action: #selector(listenGuest))
        listenBtn.bezelStyle = .rounded

        let speakBtn = NSButton(title: "Riproduci traduzione", target: self, action: #selector(speakLatest))
        speakBtn.bezelStyle = .rounded

        levelBar = NSProgressIndicator()
        levelBar.style = .bar
        levelBar.minValue = 0
        levelBar.maxValue = 1
        levelBar.doubleValue = 0
        levelBar.controlSize = .small

        let clearBtn = NSButton(title: "Cancella", target: self, action: #selector(clearAll))
        clearBtn.bezelStyle = .rounded

        row.addArrangedSubview(guestBtn)
        row.addArrangedSubview(staffBtn)
        row.addArrangedSubview(listenBtn)
        row.addArrangedSubview(speakBtn)
        row.addArrangedSubview(levelBar)
        row.addArrangedSubview(NSView()) // spacer
        row.addArrangedSubview(clearBtn)
        box.addArrangedSubview(row)
        return box
    }

    private func footer() -> NSView {
        statusLabel = NSTextField(labelWithString: "")
        statusLabel.textColor = .secondaryLabelColor
        statusLabel.font = NSFont.systemFont(ofSize: 12)
        engineLabel = NSTextField(labelWithString: "")
        engineLabel.textColor = .secondaryLabelColor
        engineLabel.font = NSFont.systemFont(ofSize: 11)
        let row = NSStackView()
        row.orientation = .horizontal
        row.spacing = 6
        row.addArrangedSubview(NSTextField(labelWithString: "🔒"))
        row.addArrangedSubview(statusLabel)
        row.addArrangedSubview(engineLabel)
        return row
    }

    // MARK: - Refresh

    private func refresh() {
        guestPopup.selectItem(at: index(of: controller.guestLanguage))
        staffPopup.selectItem(at: index(of: controller.staffLanguage))
        statusLabel.stringValue = controller.status
        engineLabel.stringValue = controller.whisperStatus()
        listenBtn.title = controller.isRecording ? "Ferma e trascrivi" : "Ascolta ospite"
        if !controller.isRecording {
            levelBar.doubleValue = 0
        }

        let full = NSMutableAttributedString()
        if controller.turns.isEmpty {
            let msg = NSAttributedString(
                string: "La conversazione apparirà qui.\nTraduci una risposta scritta o avvia un turno vocale.",
                attributes: [.foregroundColor: NSColor.secondaryLabelColor]
            )
            full.append(msg)
        }
        for turn in controller.turns {
            let who = turn.speaker == .guest ? "Ospite" : "Staff"
            full.append(NSAttributedString(string: "\(who)\n",
                attributes: [.font: NSFont.boldSystemFont(ofSize: 11), .foregroundColor: NSColor.secondaryLabelColor]))
            full.append(NSAttributedString(string: "\(turn.originalText)\n",
                attributes: [.font: NSFont.systemFont(ofSize: 13)]))
            full.append(NSAttributedString(string: "\(turn.translatedText)\n\n",
                attributes: [.font: NSFont.boldSystemFont(ofSize: 13)]))
        }
        conversationView.textStorage?.setAttributedString(full)
        conversationView.scrollToEndOfDocument(nil)
    }

    private func index(of language: Language) -> Int {
        return languages.firstIndex(where: { $0.code == language.code }) ?? 0
    }

    // MARK: - Actions

    @objc private func guestChanged(_ sender: NSPopUpButton) {
        if controller.isRecording { controller.stopRecording() }
        controller.guestLanguage = languages[sender.indexOfSelectedItem]
        controller.onUpdate?()
    }

    @objc private func staffChanged(_ sender: NSPopUpButton) {
        if controller.isRecording { controller.stopRecording() }
        controller.staffLanguage = languages[sender.indexOfSelectedItem]
        controller.onUpdate?()
    }

    @objc private func reversePressed() {
        controller.reverseLanguages()
    }

    @objc private func translateGuest() {
        let text = inputView.string
        controller.translateGuestText(text)
        inputView.string = ""
    }

    @objc private func translateStaff() {
        let text = inputView.string
        controller.translateStaffText(text)
        inputView.string = ""
    }

    @objc private func listenGuest() {
        controller.startGuestListening()
    }

    @objc private func speakLatest() {
        controller.speakLatestTranslation()
    }

    @objc private func clearAll() {
        controller.clearConversation()
        inputView.string = ""
    }
}
