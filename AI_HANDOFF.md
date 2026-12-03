# Istruzioni per continuare lo sviluppo

Stai lavorando al progetto SwiftUI macOS `Translator`, pensato per hotel,
ristoranti e accoglienza turistica.

## Obiettivo prodotto

Traduttore conversazionale multilingua, principalmente voce-a-voce, con
testo originale e traduzione entrambi visibili. Deve avere anche una modalità
di traduzione solo testo. Esempio: ospite tedesco parla, lo staff vede e ascolta
in italiano la traduzione; lo staff risponde in italiano e l'app mostra e
pronuncia la traduzione in tedesco.

## Vincoli obbligatori

- L'app deve funzionare offline dopo che i pacchetti linguistici sono stati
  scaricati/installati esplicitamente.
- Non inviare audio, trascrizioni o traduzioni a server esterni.
- Non dichiarare una funzione completata se usa un placeholder.
- Non mostrare mai testo sorgente come se fosse una traduzione.
- Rendere visibile quali coppie linguistiche e funzioni sono disponibili.
- L'utente deve poter correggere la trascrizione prima di tradurla o riprodurla.
- L'audio grezzo non va conservato, salvo scelta esplicita dell'utente.
- Gestire permesso microfono negato, modello mancante e lingua non supportata.
- Evitare dipendenze native non mantenute o con licenze incompatibili.
- Non aggiungere token, password o credenziali al repository.

## Ordine di implementazione

1. ~~Ispeziona e compila il progetto; esegui `swift test`.~~ Fatto (CI su macos-15 + macos-14).
2. ~~Documenta una proposta per ASR, traduzione e TTS locale.~~ Fatto: `docs/ENGINES.md`.
3. ~~Integra un solo flusso end-to-end italiano ↔ tedesco con modelli locali.~~
   Fatto (moderna: Apple ASR/MT/TTS; Catalina: whisper ASR + NSSpeech TTS, MT seam).
4. ~~Implementa installazione dei modelli separata dalla conversazione.~~
   Fatto (pannello Modelli + script whisper + `CatalinaModelStore`).
5. ~~Implementa ascolto a turni: avvio esplicito, trascrizione modificabile,
   traduzione, TTS, possibilità di interrompere.~~ Fatto (entrambe le varianti).
6. ~~Estendi alle altre lingue solo quando i modelli e i test lo confermano.~~
   Rimane la regola; ora tocca alla fase test hardware (`docs/TEST-OFFLINE.md`).
7. Testa il comportamento con rete disabilitata. ← **prossimo passo, sul tuo Mac**.

Mantieni i confini dei protocolli in `TranslatorCore` oppure documenta ogni
modifica architetturale. Aggiungi test per ogni motore e per errori di modello,
lingua, permessi e audio. Aggiorna il README con le limitazioni effettive.

## Traccia Catalina (`Catalina/`)

Variante parallela per macOS 10.15 con Xcode 12.4 / Swift 5.3:

- niente SwiftUI moderno, niente async/await: AppKit da codice + completion handler;
- i modelli (`Language`, `ConversationTurn`, errori) restano gemelli di quelli moderni;
- TTS reale via `NSSpeechSynthesizer`, ASR dichiarato non disponibile;
- ogni modifica ai protocolli Core va replicata (adattata) in `TranslatorCoreCatalina`
  e viceversa, tenendo le due API in pari nelle funzioni.
