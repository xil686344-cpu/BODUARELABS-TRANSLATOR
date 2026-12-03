[🇬🇧 English](README.md) · [🇮🇹 Italiano](README.it.md) · [🇪🇸 Español](README.es.md) · [🇫🇷 Français](README.fr.md) · 🇩🇪 **Deutsch**

# Translator

![Translator-Demo: Der Gast spricht, das Personal liest die Übersetzung](docs/demo-translator-de.gif)

macOS-App für Gesprächsübersetzung in Hotels, Restaurants und touristischen Einrichtungen.

![Translator-Fenster: italienischer Gast, deutsches Personal](docs/screenshot-window-de.png)

## Gewünschter Ablauf

1. Der Gast spricht in seiner Sprache.
2. Die App transkribiert die Stimme und zeigt das Transkript.
3. Eine lokale Engine übersetzt den Text in die Personalsprache.
4. Die App zeigt die Übersetzung und liest sie mit lokalem TTS vor.
5. Das Personal antwortet sprechend oder schreibend.
6. Die Antwort wird in die Gastsprache übersetzt und vorgelesen.

Ein reiner Textmodus ist ebenfalls enthalten.

## Varianten

- **Modern** (dieser Ordner, Root): SwiftUI, macOS 13+, Swift 5.9.
- **Catalina** (`Catalina/`): AppKit + Swift 5.3, läuft auf macOS 10.15+
  (Xcode 12.4). Voller Textmodus + echte Offline-Sprachausgabe
  (`NSSpeechSynthesizer`); Spracheingabe auf Catalina nicht verfügbar.
  Details in `Catalina/README-Catalina.md`, Build mit
  `Catalina/Build/crea-app-catalina.sh`.

## Aktueller Stand: Engines integriert

- **Spracheingabe (real, offline wo unterstützt)**: Speech-Framework mit
  On-Device-Erkennung, Runden-Aufnahme (erneut tippen zum Stoppen, Auto-Stopp
  nach ~3 s Stille, max. 45 s), Live-Pegel und **editierbarem Transkript** —
  korrigieren, dann Übersetzen.
- **Übersetzung (real, macOS 15+)**: System-Translation-Framework, Pakete von
  macOS verwaltet. Unter macOS 15 meldet das Paar ehrlich „fehlend“.
- **Sprachausgabe (real, offline)**: AVSpeechSynthesizer mit Systemstimmen und
  Vorschau pro Sprache im Modell-Panel.
- **Pakete**: Das Modell-Panel zeigt ASR/MT/TTS-Status pro Sprache, Installations-
  anleitungen und bereite Paare. Nach Installation läuft alles offline
  (Statusleiste „nur on-device“).
  Details: `docs/ENGINES.md`. Hardware-Checkliste: `docs/TEST-OFFLINE.md`.

## Offline-Anforderung

Sprachpakete können in einer ausdrücklichen Installationsphase geladen werden.
Nach der Installation müssen Gespräche, Transkription, Übersetzung und
Sprachsynthese ohne Netz funktionieren.

Keine Cloud-Dienste oder Netzaufrufe im Gesprächsablauf hinzufügen.
Automatische Abhängigkeits- oder Updateprüfungen müssen im Offline-Betrieb
deaktiviert sein.

Vor der Verteilung von Modellen Lizenzen, Größen, unterstützte Sprachen
und Weiterverbreitungsbedingungen prüfen.

## Bauen und Testen

Erfordert macOS 13 oder neuer und Swift 5.9 oder neuer.

    swift test
    swift run TranslatorApp

## Noch zu tun

- auf Zielhardware und im netzlosen Modus testen (`docs/TEST-OFFLINE.md`);
- Bergamot/Argos für Offline-MT in der Catalina-Variante evaluieren
  (whisper-ASR und NSSpeech-TTS laufen dort bereits);
- nur auf weitere Sprachen erweitern, wenn Modelle und Tests es bestätigen.

## Monterey auf Mac Pro 2013 (Trashcan): TIPPS und WORKAROUNDS

Gedacht für diesen Mac: **Mac Pro 2013 (MacPro6,1, Trashcan) — 6-Kern-Xeon, 64 GB RAM, doppelte AMD FirePro D500 — mit macOS Monterey (12.x)**, dem letzten offiziellen macOS für dieses Gerät. Catalina wird weiterhin unterstützt: unten zusätzliche Hinweise für Monterey.

- **Xcode auf Monterey**: Das neueste installierbare Xcode ist **14.2** (14.3 braucht Ventura). Baut Intel-nativ: Skripte in `Build/` und `scripts/` laufen unverändert.
- **Erster Start**: Rechtsklick auf die App → Öffnen; dann **Mikrofon** und **Bedienungshilfen** in Systemeinstellungen → Datenschutz & Sicherheit erlauben.
- **CPU, nicht GPU**: Whisper und lokale Engines laufen auf der 6-Kern-CPU — `tiny/base` fast Echtzeit, größere langsamer, aber mit 64 GB OK.
- **WORKAROUND Version**: Die moderne Variante braucht macOS 13+ und läuft NICHT auf dem Trashcan → nimm die **Catalina/**-Variante (`Catalina/Build/crea-app-catalina.sh`: AppKit, echter Offline-Text + -Sprache). Das Translation-Framework (macOS 15+) meldet auf Monterey ehrlich „fehlend“: erwartet, kein Fehler.

## Lizenz

MIT — siehe `LICENSE`.










<p align="center">BoduareLabs ©</p>
