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

## Current state

This repository holds the SwiftUI skeleton, the conversation models,
the interfaces for local engines and an initial UI. It does not yet contain
ASR, translation or TTS engines. The UI states explicitly when a feature
is unavailable; it never shows invented results as translations.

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

- choose and integrate a locally-running ASR engine;
- capture microphone audio, handle permissions and conversation turns;
- choose and integrate offline translation models and language pairs;
- implement model-pack install, verification and removal;
- integrate per-language local TTS and audio preview;
- add error handling, interruption, noise and transcript correction;
- test on target hardware with networking disabled.

## License

MIT — see `LICENSE`.










<p align="center">BoduareLabs ©</p>
