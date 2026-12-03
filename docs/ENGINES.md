# Motori: ASR, traduzione, TTS

Come l'app capisce la voce, traduce e parla — tutto locale dopo l'installazione.

## Variante moderna (macOS 13+, Swift 5.9)

| Funzione | Motore | Offline | Note |
|---|---|---|---|
| ASR (dettatura) | Speech framework, `SFSpeechRecognizer` on-device | Sì, dove il sistema lo supporta per la lingua | Altrimenti online con avviso; permessi microfono + riconoscimento richiesti all'avvio del turno |
| Traduzione | Translation framework (`TranslationSession`) | Sì | Richiede **macOS 15+**; pacchetti gestiti dal sistema (Impostazioni → Lingua e Zona). Sotto macOS 15 la coppia risulta "mancante" con messaggio onesto |
| TTS (voce) | `AVSpeechSynthesizer`, voci di sistema | Sì | Voci scaricabili in Impostazioni → Accessibilità → Contenuto letto ad alta voce; anteprima nel pannello Modelli |
| Sorveglianza rete | `NWPathMonitor` (`OfflineGuard`) | — | In assenza di rete la barra di stato passa a "solo on-device" |

### Dettagli ASR

- `requiresOnDeviceRecognition = true` quando supportato: nessun audio lascia il Mac.
- Turno a durata controllata: stop su secondo tocco, silenzio > 3 s dopo il parlato,
  durata massima 45 s. Il livello del microfono alimenta il meter in UI e serve
  a distinguere silenzio/rumore/parlato (soglia RMS 0.02, vedi `rms(of:)`).
- La trascrizione (parziali + finale) finisce nel campo di testo **modificabile**:
  correggi e premi Traduci. L'audio grezzo non viene conservato.

### Dettagli traduzione

- Una `TranslationSession` per chiamata; errori di pacchetto mancante diventano
  `TranslatorError.missingTranslationModel`, mostrato tal quale in UI.
- `ModelStore` interroga `LanguageAvailability().installedLanguages`: il pannello
  Modelli elenca per ogni coppia ospite→lingua se è pronta, da scaricare o non
  supportata dal sistema operativo.

### Licenze e dimensioni

- Motori Apple: inclusi nel sistema, nessun download nostro, nessuna licenza aggiuntiva.
- Pacchetti lingua Apple: dimensioni variabili (centinaia di MB), gestiti e
  rimossi solo da Impostazioni di Sistema (l'app non può rimuoverli: `canRemove = false`).

## Variante Catalina (macOS 10.15, Swift 5.3)

| Funzione | Motore | Offline | Note |
|---|---|---|---|
| ASR (dettatura) | **whisper.cpp** (CLI `whisper-cli`, modelli ggml) | Sì | Integrato in `Catalina/`: registrazione WAV 16 kHz via `AVAudioEngine`, trascrizione a fine turno, testo nel campo modificabile |
| Traduzione | — (seam pronto) | — | Su 10.15 non esiste MT offline di sistema. Strada documentata: Bergamot/Argos da integrare; la UI dichiara "modello non installato" invece di inventare |
| TTS (voce) | `NSSpeechSynthesizer`, voci di sistema | Sì | Reale e funzionante |

### whisper.cpp: versioni e pesi

- Sorgente: tag stabile di whisper.cpp, build CPU (`cmake -B build`, niente Metal su 10.15).
- Script: `Catalina/scripts/setup-whisper.sh` (compila), `Catalina/scripts/download-model.sh [tiny|base]`
  (scarica da Hugging Face). Default **tiny multilingue** (~75 MB, veloce su Intel),
  opzione **base** (~142 MB, più accurato). Coprono de/it/en/fr/es/pt/nl.
- Licenza whisper.cpp: MIT. Modelli: open (vedi la model card su Hugging Face prima di ridistribuire).
- Il binario viene impacchettato in `TranslatorCatalina.app/Contents/MacOS/` dallo script di build;
  i modelli stanno in `~/Library/Application Support/TranslatorCatalina/models/`.

## Cosa resta onestamente fuori

- Traduzione offline su Catalina (serve Bergamot/Argos: pesante, da valutare sul Mac target).
- Rimozione pacchetti Apple dal codice (solo da Impostazioni di Sistema).
- Diarizzazione (chi parla) e riduzione rumore avanzata: il meter RMS copre i casi base.
