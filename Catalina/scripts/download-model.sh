#!/bin/bash
# Scarica il modello whisper multilingue (tiny ~75 MB default, base ~142 MB).
# Uso: bash Catalina/scripts/download-model.sh [tiny|base]
set -e
VARIANT="${1:-tiny}"
case "$VARIANT" in
  tiny|base) ;;
  *) echo "Uso: $0 [tiny|base]"; exit 1 ;;
esac

DEST="$HOME/Library/Application Support/TranslatorCatalina/models"
mkdir -p "$DEST"
FILE="ggml-$VARIANT.bin"
URL="https://huggingface.co/ggerganov/whisper.cpp/resolve/main/$FILE"

if [ -f "$DEST/$FILE" ]; then
  echo "Già presente: $DEST/$FILE"
  exit 0
fi
echo "Scarico $FILE (~$([ "$VARIANT" = tiny ] && echo 75 || echo 142) MB) in $DEST ..."
curl -L --fail -o "$DEST/$FILE" "$URL"
echo "OK: $DEST/$FILE ($(du -h "$DEST/$FILE" | cut -f1))"
echo "Verifica licenza/uso del modello sulla model card prima di ridistribuirlo."
