# Translator — variante Catalina (10.15)

Variante parallela dell'app per i Mac che non possono usare la versione
moderna (macOS 13+). Stessa logica di conversazione, tecnologia d'epoca:
**AppKit da codice + Swift 5.3**, compila con **Xcode 12.4**.

## Cosa funziona davvero

- Traduzione solo testo: selettori ospite/staff, inversione, log conversazione,
  cancella, stati onesti quando manca il modello (nessuna traduzione inventata).
- **Voce in uscita reale e offline**: `NSSpeechSynthesizer` con le voci di
  sistema (sceglie da sola la voce italiana/tedesca/… se installata).
- Ascolto vocale: **non disponibile** — su Catalina non esiste dettatura
  offline per sviluppatori. Il pulsante lo dice chiaro. Strada futura:
  motore esterno (es. whisper via CLI) + correzione trascrizione.

## Requisiti

- Mac con Catalina 10.15+ e Xcode 12.4 (o Command Line Tools 12.4).
- Verifica: `swift --version` deve dire 5.3.x.

## Build e test

    cd Catalina
    swift test
    bash Build/crea-app-catalina.sh   # -> TranslatorCatalina.app

Trascina `TranslatorCatalina.app` in Applicazioni. Primo avvio:
click destro → Apri.

## Differenze con la versione moderna (root del repo)

| | Catalina (`Catalina/`) | Moderna (root) |
|---|---|---|
| Sistema | macOS 10.15+ | macOS 13+ |
| UI | AppKit da codice | SwiftUI |
| Swift | 5.3 (niente async/await) | 5.9 (async/await) |
| TTS | NSSpeechSynthesizer (reale) | provider locale da collegare |
| ASR | non disponibile (onesto) | da collegare |
| Bundle | `com.boduarelabs.translator-catalina` | da definire |

I modelli di conversazione (`Language`, `ConversationTurn`, errori) sono
volutamente gemelli: quando colleghi un motore di traduzione reale, la stessa
forma dati vale per entrambe.

## Struttura

```
Catalina/
  Package.swift                  swift-tools 5.3, macOS 10.15
  Sources/TranslatorCoreCatalina/  modelli + protocolli (completion handler)
  Sources/TranslatorCatalinaApp/   AppKit: delegate, finestra, controller, voci
  Tests/                           XCTest sincroni
  Resources/Info.plist             bundle id, versioni, permessi microfono
  Build/crea-app-catalina.sh       compila + impacchetta la .app
```
