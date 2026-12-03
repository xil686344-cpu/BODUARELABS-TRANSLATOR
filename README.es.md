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

## Estado actual

Este repositorio contiene el esqueleto SwiftUI, los modelos de conversación,
las interfaces para motores locales y una UI inicial. Aún no contiene motores
ASR, traducción ni TTS. La UI declara explícitamente cuando una función
no está disponible; nunca presenta resultados inventados como traducciones.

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

- elegir e integrar un motor ASR que funcione localmente;
- capturar audio del micrófono, gestionar permisos y turnos conversacionales;
- elegir e integrar modelos de traducción sin conexión y pares de idiomas;
- implementar instalación, verificación y eliminación de paquetes de modelos;
- integrar TTS local por idioma y prueba de audio;
- añadir gestión de errores, interrupción, ruido y corrección de la transcripción;
- probar en el hardware de destino y en modo sin red.

## Licencia

MIT — ver `LICENSE`.










<p align="center">BoduareLabs ©</p>
