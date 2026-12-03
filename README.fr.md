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

## État actuel : moteurs intégrés

- **Voix (réelle, hors ligne quand supporté)** : Speech framework avec
  reconnaissance on-device, écoute par tours (retouchez pour arrêter, arrêt
  auto après ~3 s de silence, max 45 s), niveau en direct et **transcription
  modifiable** — corrigez puis Traduire.
- **Traduction (réelle, macOS 15+)** : Translation framework système, packs
  gérés par macOS. Sous macOS 15 le couple déclare honnêtement « manquant ».
- **Voix de sortie (réelle, hors ligne)** : AVSpeechSynthesizer avec voix
  système et aperçu par langue dans le panneau Modèles.
- **Packs** : le panneau Modèles montre l'état ASR/MT/TTS par langue, comment
  installer les manquants et quels couples sont prêts. Tout marche hors ligne
  après installation (barre « on-device uniquement »).
  Détails : `docs/ENGINES.md`. Checklist matériel : `docs/TEST-OFFLINE.md`.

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

- tester sur le matériel cible et en mode sans réseau (`docs/TEST-OFFLINE.md`) ;
- évaluer Bergamot/Argos pour la MT hors ligne sur la variante Catalina
  (ASR whisper et TTS NSSpeech y marchent déjà) ;
- étendre à d'autres langues seulement quand modèles et tests le confirment.

## Monterey sur Mac Pro 2013 (Trashcan) : TIPS et SOLUTIONS

Pensé pour ce Mac : **Mac Pro 2013 (MacPro6,1, Trashcan) — Xeon 6 cœurs, 64 Go de RAM, double AMD FirePro D500 — sous macOS Monterey (12.x)**, le dernier macOS officiel pour cette machine. Catalina reste pris en charge : ci-dessous des notes pour Monterey.

- **Xcode sur Monterey** : le plus récent installable est **14.2** (14.3 exige Ventura). Compile en Intel natif : les scripts de `Build/` et `scripts/` marchent tels quels.
- **Premier lancement** : clic droit sur l'app → Ouvrir ; puis autorise **Micro** et **Accessibilité** dans Réglages Système → Confidentialité et Sécurité.
- **CPU, pas GPU** : whisper et les moteurs locaux tournent sur le CPU 6 cœurs — modèles `tiny/base` quasi temps réel, les gros plus lents mais OK avec 64 Go.
- **WORKAROUND version** : la variante Moderne exige macOS 13+ et NE tourne PAS sur le Trashcan → utilise la variante **Catalina/** (`Catalina/Build/crea-app-catalina.sh` : AppKit, vrai texte + voix hors-ligne). Le framework Translation (macOS 15+) déclare honnêtement « manquant » sur Monterey : c'est prévu, pas un bug.

## Licence

MIT — voir `LICENSE`.










<p align="center">BoduareLabs ©</p>
