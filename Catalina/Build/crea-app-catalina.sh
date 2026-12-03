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

echo "Creata $APP — trascinala in Applicazioni (primo avvio: click destro → Apri)."
