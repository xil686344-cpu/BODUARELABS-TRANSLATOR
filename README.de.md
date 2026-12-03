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

## Aktueller Stand

Dieses Repository enthält das SwiftUI-Gerüst, die Gesprächsmodelle,
die Schnittstellen für lokale Engines und eine erste UI. Es enthält noch keine
ASR-, Übersetzungs- oder TTS-Engines. Die UI sagt ausdrücklich, wenn eine
Funktion nicht verfügbar ist; sie zeigt niemals erfundene Ergebnisse als
Übersetzungen an.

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

- lokal laufende ASR-Engine wählen und integrieren;
- Mikrofon-Audio erfassen, Berechtigungen und Gesprächsrunden verwalten;
- Offline-Übersetzungsmodelle und Sprachpaare wählen und integrieren;
- Installation, Prüfung und Entfernung von Modellpaketen implementieren;
- lokales TTS pro Sprache und Audio-Vorschau integrieren;
- Fehlerbehandlung, Unterbrechung, Rauschen und Transkriptkorrektur hinzufügen;
- auf Zielhardware und im netzlosen Modus testen.

## Lizenz

MIT — siehe `LICENSE`.










<p align="center">BoduareLabs ©</p>
