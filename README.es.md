[🇬🇧 English](README.md) · [🇮🇹 Italiano](README.it.md) · 🇪🇸 **Español** · [🇫🇷 Français](README.fr.md) · [🇩🇪 Deutsch](README.de.md)

# Translator

![Demo de Translator: el huésped habla, el personal lee la traducción](docs/demo-translator-es.gif)

App para macOS de traducción conversacional en hoteles, restaurantes y lugares turísticos.

![Ventana de Translator: huésped alemán, personal español](docs/screenshot-window-es.png)

## Flujo deseado

1. El huésped habla en su idioma.
2. La app transcribe la voz y muestra la transcripción.
3. Un motor local traduce el texto al idioma del personal.
4. La app muestra la traducción y la lee con TTS local.
5. El personal responde hablando o escribiendo.
6. La respuesta se traduce al idioma del huésped y se lee en voz alta.

También se incluye un modo solo texto.

## Variantes

- **Moderna** (esta carpeta, raíz): SwiftUI, macOS 13+, Swift 5.9.
- **Catalina** (`Catalina/`): AppKit + Swift 5.3, funciona en macOS 10.15+
  (Xcode 12.4). Texto completo + voz de salida real sin conexión
  (`NSSpeechSynthesizer`); entrada de voz no disponible en Catalina.
  Detalles en `Catalina/README-Catalina.md`, compilación con
  `Catalina/Build/crea-app-catalina.sh`.

## Estado actual: motores integrados

- **Voz (real, sin conexión donde se admita)**: Speech framework con
  reconocimiento on-device, escucha por turnos (toca para parar, stop
  automático tras ~3 s de silencio, máx. 45 s), medidor de nivel y
  **transcripción editable** — corrígela y pulsa Traducir.
- **Traducción (real, macOS 15+)**: Translation framework del sistema,
  paquetes gestionados por macOS. Debajo de macOS 15 el par dice "falta".
- **Voz de salida (real, sin conexión)**: AVSpeechSynthesizer con voces del
  sistema y vista previa por idioma en el panel Modelos.
- **Paquetes**: el panel Modelos muestra el estado ASR/MT/TTS por idioma, cómo
  instalar los que falten y qué pares están listos. Todo funciona sin red tras
  la instalación (la barra pasa a "solo on-device").
  Detalles: `docs/ENGINES.md`. Lista hardware: `docs/TEST-OFFLINE.md`.

## Requisito sin conexión

Los paquetes de idiomas pueden descargarse durante una fase explícita
de instalación. Después de la instalación, conversaciones, transcripción,
traducción y síntesis de voz deben funcionar sin red.

No añadir servicios en la nube ni llamadas de red a la ruta conversacional.
Las comprobaciones automáticas de dependencias o actualizaciones deben estar
desactivadas durante el uso sin conexión.

Antes de distribuir modelos, verificar licencias, tamaños, idiomas admitidos
y condiciones de redistribución.

## Compilación y pruebas

Requiere macOS 13 o posterior y Swift 5.9 o posterior.

    swift test
    swift run TranslatorApp

## Trabajo pendiente

- probar en el hardware de destino y en modo sin red (`docs/TEST-OFFLINE.md`);
- evaluar Bergamot/Argos para la MT sin conexión en la variante Catalina
  (ASR whisper y TTS NSSpeech ya funcionan allí);
- extender a más idiomas solo cuando los modelos y los tests lo confirmen.

## Monterey en Mac Pro 2013 (Trashcan): TIPS y SOLUCIONES

Pensado para este Mac: **Mac Pro 2013 (MacPro6,1, Trashcan) — Xeon de 6 núcleos, 64 GB de RAM, doble AMD FirePro D500 — con macOS Monterey (12.x)**, el último macOS oficial para esta máquina. Catalina sigue siendo compatible: abajo hay notas adicionales para Monterey.

- **Xcode en Monterey**: el último instalable es **14.2** (14.3 exige Ventura). Compila Intel nativo: los scripts de `Build/` y `scripts/` funcionan tal cual.
- **Primer inicio**: clic derecho en la app → Abrir; luego permite **Micrófono** y **Accesibilidad** en Ajustes del Sistema → Privacidad y Seguridad.
- **CPU, no GPU**: whisper y los motores locales corren en la CPU de 6 núcleos — modelos `tiny/base` casi en tiempo real, los grandes más lentos pero bien con 64 GB.
- **WORKAROUND versión**: la variante Moderna exige macOS 13+ y NO corre en el Trashcan → usa la variante **Catalina/** (`Catalina/Build/crea-app-catalina.sh`: AppKit, texto + voz offline reales). El Translation framework (macOS 15+) declara «ausente» en Monterey: es lo previsto, no un error.

## Licencia

MIT — ver `LICENSE`.










<p align="center">BoduareLabs ©</p>
