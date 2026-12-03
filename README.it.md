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

## Stato attuale

Questa repository contiene lo scheletro SwiftUI, i modelli di conversazione,
le interfacce per motori locali e una UI iniziale. Non contiene ancora motori
ASR, traduzione o TTS. La UI dichiara esplicitamente quando una funzione
non è disponibile; non presenta risultati inventati come traduzioni.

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

- scegliere e integrare un motore ASR che funzioni localmente;
- acquisire audio dal microfono, gestire permessi e turni conversazionali;
- scegliere e integrare modelli di traduzione offline e coppie linguistiche;
- implementare installazione, verifica e rimozione dei pacchetti modello;
- integrare TTS locale per lingua e prova audio;
- aggiungere gestione di errori, interruzione, rumore e correzione della trascrizione;
- testare su hardware target e in modalità senza rete.

## Licenza

MIT — vedi `LICENSE`.










<p align="center">BoduareLabs ©</p>
