🇬🇧 **English** · [🇮🇹 Italiano](README.it.md) · [🇪🇸 Español](README.es.md) · [🇫🇷 Français](README.fr.md) · [🇩🇪 Deutsch](README.de.md)

# Translator

![Translator demo: guest speaks, staff reads the translation](docs/demo-translator-en.gif)

macOS app for conversational translation in hotels, restaurants and tourist venues.

![Translator window: German guest, English staff](docs/screenshot-window-en.png)

## Desired flow

1. The guest speaks in their own language.
2. The app transcribes the voice and shows the transcript.
3. An offline local engine translates the text into the staff language.
4. The app shows the translation and reads it aloud with local TTS.
5. The staff replies by speaking or writing.
6. The reply is translated into the guest language and spoken aloud.

A text-only mode is also included.

## Variants

- **Modern** (this folder, root): SwiftUI, macOS 13+, Swift 5.9.
- **Catalina** (`Catalina/`): AppKit + Swift 5.3, runs on macOS 10.15+
  (Xcode 12.4). Full text mode + real offline voice output
  (`NSSpeechSynthesizer`); voice input not available on Catalina.
  Details in `Catalina/README-Catalina.md`, build with
  `Catalina/Build/crea-app-catalina.sh`.

## Current state: engines integrated

- **Voice input (real, offline where supported)**: Speech framework with
  on-device recognition, turn-based listening (tap again to stop, silence
  auto-stop after ~3 s, 45 s cap), live level meter and **editable transcript**
  — correct it, then press Translate.
- **Translation (real, macOS 15+)**: system Translation framework, language packs
  managed by macOS. Below macOS 15 the pair honestly reports "missing".
- **Voice output (real, offline)**: AVSpeechSynthesizer with system voices and
  per-language sample preview in the Models panel.
- **Model packs**: the Models panel shows ASR/MT/TTS status per language, how to
  install missing packs, and which pairs are ready. Everything runs offline once
  packs are installed (status bar switches to "on-device only" with no network).
- Any new action interrupts running audio; errors map to clear messages.
  Details: `docs/ENGINES.md`. Hardware checklist: `docs/TEST-OFFLINE.md`.

## Offline requirement

Language packs can be downloaded during an explicit installation phase.
After installation, conversations, transcription, translation and speech
synthesis must work with no network.

Do not add cloud services or network calls to the conversation path.
Automatic dependency or update checks must be disabled during offline use.

Before shipping models, verify licenses, sizes, supported languages
and redistribution terms.

## Build and test

Requires macOS 13 or later and Swift 5.9 or later.

    swift test
    swift run TranslatorApp

## Still to do

- test on target hardware with networking disabled (`docs/TEST-OFFLINE.md`);
- evaluate Bergamot/Argos for offline MT on the Catalina variant
  (whisper ASR and NSSpeech TTS already work there);
- extend to more languages only after models and tests confirm them.

## License

MIT — see `LICENSE`.










<p align="center">BoduareLabs ©</p>
