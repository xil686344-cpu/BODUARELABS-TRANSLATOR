[🇬🇧 English](README.md) · [🇮🇹 Italiano](README.it.md) · [🇪🇸 Español](README.es.md) · 🇫🇷 **Français** · [🇩🇪 Deutsch](README.de.md)

# Translator

![Démo de Translator : le client parle, le personnel lit la traduction](docs/demo-translator-fr.gif)

App macOS de traduction conversationnelle pour hôtels, restaurants et lieux touristiques.

![Fenêtre de Translator : client allemand, personnel français](docs/screenshot-window-fr.png)

## Flux souhaité

1. Le client parle dans sa langue.
2. L'app transcrit la voix et affiche la transcription.
3. Un moteur local traduit le texte dans la langue du personnel.
4. L'app affiche la traduction et la lit avec un TTS local.
5. Le personnel répond en parlant ou en écrivant.
6. La réponse est traduite dans la langue du client et lue à voix haute.

Un mode texte seul est également inclus.

## Variantes

- **Moderne** (ce dossier, racine) : SwiftUI, macOS 13+, Swift 5.9.
- **Catalina** (`Catalina/`) : AppKit + Swift 5.3, fonctionne sur macOS 10.15+
  (Xcode 12.4). Texte complet + voix de sortie réelle hors ligne
  (`NSSpeechSynthesizer`) ; entrée vocale indisponible sur Catalina.
  Détails dans `Catalina/README-Catalina.md`, compilation avec
  `Catalina/Build/crea-app-catalina.sh`.

## État actuel

Ce dépôt contient le squelette SwiftUI, les modèles de conversation,
les interfaces pour moteurs locaux et une UI initiale. Il ne contient pas
encore de moteurs ASR, traduction ou TTS. L'UI déclare explicitement quand une
fonction est indisponible ; elle ne présente jamais de résultats inventés
comme traductions.

## Exigence hors ligne

Les packs de langues peuvent être téléchargés pendant une phase explicite
d'installation. Après l'installation, conversations, transcription,
traduction et synthèse vocale doivent fonctionner sans réseau.

Ne pas ajouter de services cloud ni d'appels réseau au parcours
conversationnel. Les contrôles automatiques de dépendances ou de mises à jour
doivent être désactivés pendant l'usage hors ligne.

Avant de distribuer des modèles, vérifier licences, tailles, langues prises
en charge et conditions de redistribution.

## Compilation et tests

Requiert macOS 13 ou ultérieur et Swift 5.9 ou ultérieur.

    swift test
    swift run TranslatorApp

## Reste à faire

- choisir et intégrer un moteur ASR fonctionnant localement ;
- capturer l'audio du micro, gérer autorisations et tours conversationnels ;
- choisir et intégrer des modèles de traduction hors ligne et paires de langues ;
- implémenter installation, vérification et suppression des packs de modèles ;
- intégrer un TTS local par langue et aperçu audio ;
- ajouter gestion d'erreurs, interruption, bruit et correction de la transcription ;
- tester sur le matériel cible et en mode sans réseau.

## Licence

MIT — voir `LICENSE`.










<p align="center">BoduareLabs ©</p>
