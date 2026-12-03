# Test su hardware target e in modalità senza rete

I test automatici (`swift test`) girano anche in CI e coprono modelli, errori,
parsing, turni e interruzioni con motori finti. Quello che segue si fa **sul Mac
vero**, perché richiede microfono, voci e pacchetti di sistema.

## Preparazione

1. `swift test` verde in locale.
2. Pannello Modelli: verifica che ASR/TTS/MT risultino pronti per le lingue del test.
3. Attiva la registrazione schermo (QuickTime) se vuoi allegare prove.

## Matrice offline (Wi-Fi spento + scollega il cavo)

| # | Prova | Atteso |
|---|---|---|
| 1 | Traduci testo it→de senza rete | Turno creato, "Traduzione completata offline" |
| 2 | Detta in tedesco senza rete (moderna, lingua on-device) | Trascrizione nel campo, correggibile, traducibile |
| 3 | Detta in una lingua solo-online senza rete | Messaggio chiaro (non crash, non invenzioni) |
| 4 | Riproduci traduzione senza rete | Voce di sistema nella lingua giusta |
| 5 | Barra di stato | Dice "solo on-device" |
| 6 | Catalina: detta senza rete (modello whisper scaricato prima) | Trascrizione nel campo dopo lo stop |

## Permessi e rumore

| # | Prova | Atteso |
|---|---|---|
| 7 | Nega il microfono a livello di sistema, premi Ascolta | "accesso al microfono non autorizzato" + come riabilitarlo |
| 8 | Premi Ascolta e resta in silenzio | Stop automatico dopo ~3 s di silenzio |
| 9 | Parla 60 s di fila | Stop alla durata massima, trascrizione parziale conservata |
| 10 | Rumore forte (TV vicina) | Il meter si muove ma non parte traduzione da solo; la correzione manuale risolve |

## Interruzioni e correzione

| # | Prova | Atteso |
|---|---|---|
| 11 | Mentre la voce legge, premi Traduci | La voce si ferma subito, parte la traduzione |
| 12 | Mentre ascolta, premi Cancella o inverti lingue | Microfono fermo, stato coerente |
| 13 | Trascrizione sbagliata → correggi a mano → Traduci | Traduce il testo corretto, turno marcato come voce |
| 14 | Premi Riproduci senza turni | "Niente da riprodurre", nessun crash |

## Coppie linguistiche

Ripeti le prove 1–2 per ogni coppia che dichiari supportata (minimo it↔de).
Se una coppia fallisce per pacchetto mancante, il pannello Modelli deve dirlo
**prima** che l'utente provi a usarla.

## Catalina specifica

- `bash Catalina/scripts/setup-whisper.sh` poi `download-model.sh tiny`: verifica
  che `whisper-cli` risponda e che il modello stia in Application Support.
- Detta 3 frasi tedesche con rumore di fondo: la trascrizione deve essere
  correggibile nel campo; `Catalina/Tests` copre il parsing, non l'orecchio.
