[🇬🇧 English](README.md) · 🇮🇹 **Italiano** · [🇪🇸 Español](README.es.md) · [🇫🇷 Français](README.fr.md) · [🇩🇪 Deutsch](README.de.md)

# Translator

![Demo di Translator: l'ospite parla, lo staff legge la traduzione](docs/demo-translator-it.gif)

App macOS per la traduzione conversazionale in hotel, ristoranti e luoghi turistici.

![Finestra di Translator: ospite tedesco, staff italiano](docs/screenshot-window-it.png)

## Flusso desiderato

1. L'ospite parla nella sua lingua.
2. L'app trascrive la voce e mostra la trascrizione.
3. Un motore locale traduce il testo nella lingua dello staff.
4. L'app mostra la traduzione e la legge con TTS locale.
5. Lo staff risponde parlando o scrivendo.
6. La risposta viene tradotta nella lingua dell'ospite e letta ad alta voce.

È prevista anche una modalità solo testo.

## Varianti

- **Moderna** (questa cartella, root): SwiftUI, macOS 13+, Swift 5.9.
- **Catalina** (`Catalina/`): AppKit + Swift 5.3, gira su macOS 10.15+
  (Xcode 12.4). Testo completo + voce in uscita reale offline
  (`NSSpeechSynthesizer`); ascolto vocale non disponibile su Catalina.
  Dettagli in `Catalina/README-Catalina.md`, build con
  `Catalina/Build/crea-app-catalina.sh`.

## Stato attuale: motori integrati

- **Ascolto vocale (reale, offline dove supportato)**: Speech framework con
  riconoscimento on-device, ascolto a turni (ritocca per fermare, stop
  automatico dopo ~3 s di silenzio, max 45 s), level meter e **trascrizione
  modificabile** — correggila e premi Traduci.
- **Traduzione (reale, macOS 15+)**: Translation framework di sistema, pacchetti
  gestiti da macOS. Sotto macOS 15 la coppia dichiara onestamente "mancante".
- **Voce in uscita (reale, offline)**: AVSpeechSynthesizer con voci di sistema
  e anteprima per lingua nel pannello Modelli.
- **Pacchetti modello**: il pannello Modelli mostra lo stato ASR/MT/TTS per lingua,
  come installare i pacchetti mancanti e quali coppie sono pronte. Tutto gira offline
  dopo l'installazione (la barra passa a "solo on-device" senza rete).
- Ogni nuova azione interrompe l'audio in corso; gli errori diventano messaggi chiari.
  Dettagli: `docs/ENGINES.md`. Checklist hardware: `docs/TEST-OFFLINE.md`.

## Requisito offline

I pacchetti linguistici possono essere scaricati durante una fase esplicita
di installazione. Dopo l'installazione, conversazioni, trascrizione,
traduzione e sintesi vocale devono funzionare senza rete.

Non aggiungere servizi cloud o chiamate di rete nel percorso conversazionale.
Un controllo automatico delle dipendenze o degli aggiornamenti deve essere
disattivato durante l'uso offline.

Prima di distribuire modelli, verificare licenze, dimensioni, lingue supportate
e condizioni di redistribuzione.

## Build e test

Richiede macOS 13 o successivo e Swift 5.9 o successivo.

    swift test
    swift run TranslatorApp

## Lavoro ancora necessario

- testare su hardware target e in modalità senza rete (`docs/TEST-OFFLINE.md`);
- valutare Bergamot/Argos per la MT offline sulla variante Catalina
  (ASR whisper e TTS NSSpeech già funzionanti lì);
- estendere ad altre lingue solo quando modelli e test lo confermano.

## Licenza

MIT — vedi `LICENSE`.










<p align="center">BoduareLabs ©</p>
