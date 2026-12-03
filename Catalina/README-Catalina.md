# Translator — variante Catalina (10.15)

Variante parallela dell'app per i Mac che non possono usare la versione
moderna (macOS 13+). Stessa logica di conversazione, tecnologia d'epoca:
**AppKit da codice + Swift 5.3**, compila con **Xcode 12.4**.

## Cosa funziona davvero

- Traduzione solo testo: selettori ospite/staff, inversione, log conversazione,
  cancella, stati onesti quando manca il modello (nessuna traduzione inventata).
- **Ascolto vocale reale e offline**: registrazione WAV 16 kHz via `AVAudioEngine`
  + trascrizione con **whisper.cpp** (`whisper-cli` + modello ggml multilingue).
  Stop su secondo tocco, silenzio > 3 s o 60 s; meter di livello; la trascrizione
  finisce nel campo **modificabile** (correggi e premi Traduci).
- **Voce in uscita reale e offline**: `NSSpeechSynthesizer` con le voci di sistema.
- Stato whisper nella barra in basso ("whisper ✓ offline" oppure cosa manca).

## Requisiti

- Mac con Catalina 10.15+ e Xcode 12.4 (o Command Line Tools 12.4) + cmake.
- Verifica: `swift --version` deve dire 5.3.x.

## Installazione motori (una volta sola)

```bash
cd Catalina
bash scripts/setup-whisper.sh        # compila whisper.cpp (serve cmake: brew install cmake)
bash scripts/download-model.sh tiny  # modello multilingue ~75 MB (oppure base ~142 MB)
swift test
bash Build/crea-app-catalina.sh      # -> TranslatorCatalina.app
```

Trascina `TranslatorCatalina.app` in Applicazioni. Primo avvio:
click destro → Apri. I modelli stanno in
`~/Library/Application Support/TranslatorCatalina/models/`.

## Test hardware e offline

Vedi `docs/TEST-OFFLINE.md` (matrice completa). Su Catalina in particolare:
dopo `download-model.sh`, detta 3 frasi in tedesco senza rete e verifica che
la trascrizione arrivi nel campo modificabile.

## Differenze con la versione moderna (root del repo)

| | Catalina (`Catalina/`) | Moderna (root) |
|---|---|---|
| Sistema | macOS 10.15+ | macOS 13+ (MT offline: macOS 15+) |
| UI | AppKit da codice | SwiftUI (+ pannello Modelli) |
| Swift | 5.3 (niente async/await) | 5.9 (async/await) |
| TTS | NSSpeechSynthesizer (reale) | AVSpeechSynthesizer (reale) |
| ASR | whisper.cpp (reale, offline) | Speech on-device (reale) |
| MT | seam onesto (Bergamot/Argos da valutare) | Translation framework (reale, macOS 15+) |
| Bundle | `com.boduarelabs.translator-catalina` | da definire |

## Struttura

```
Catalina/
  Package.swift                        swift-tools 5.3, macOS 10.15
  Sources/TranslatorCoreCatalina/       modelli + protocolli + ModelStore + WhisperSupport
  Sources/TranslatorCatalinaApp/       AppKit: delegate, finestra, controller, voci,
                                       AudioRecorder, WhisperEngine, WhisperSpeechRecognizer
  Tests/                               XCTest sincroni (modelli, errori, whisper parse)
  Resources/Info.plist                 bundle id, versioni, permessi microfono
  Build/crea-app-catalina.sh           compila + impacchetta la .app (+ whisper-cli)
  scripts/setup-whisper.sh             compila whisper.cpp (cmake)
  scripts/download-model.sh            scarica il modello ggml (tiny/base)
```
