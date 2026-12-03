#!/bin/bash
# Crea TranslatorCatalina.app dal pacchetto Swift (Catalina 10.15+, Xcode 12.4).
set -e
cd "$(dirname "$0")/.."

swift build -c release

BIN="$(swift build -c release --show-bin-path)/TranslatorCatalinaApp"
APP="TranslatorCatalina.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/"
cp Resources/Info.plist "$APP/Contents/"

# Impacchetta whisper-cli se già compilato (altrimenti: scripts/setup-whisper.sh).
if [ -x "scripts/whisper.cpp/build/bin/whisper-cli" ]; then
  cp "scripts/whisper.cpp/build/bin/whisper-cli" "$APP/Contents/MacOS/"
  echo "whisper-cli impacchettato nella app."
else
  echo "NOTA: whisper-cli non trovato — l'ascolto vocale chiederà di compilare"
  echo "con bash Catalina/scripts/setup-whisper.sh (vedi README-Catalina.md)."
fi

echo "Creata $APP — trascinala in Applicazioni (primo avvio: click destro → Apri)."
