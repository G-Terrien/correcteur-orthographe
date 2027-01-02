# Correcteur d'orthographe (clé API)

[![Version](https://img.shields.io/badge/dynamic/json?label=version&query=%24.tag_name&url=https%3A%2F%2Fapi.github.com%2Frepos%2FG-Terrien%2Fcorrecteur-orthographe%2Freleases%2Flatest)](https://github.com/G-Terrien/correcteur-orthographe/releases/latest)
[![Télécharger la dernière version](https://img.shields.io/badge/t%C3%A9l%C3%A9charger-derni%C3%A8re%20version-brightgreen)](https://github.com/G-Terrien/correcteur-orthographe/releases/latest)

Outil Windows de correction d'orthographe et de reformulation, piloté par une clé API. Sélectionnez du texte dans n'importe quelle application, déclenchez l'outil, et le texte sélectionné est remplacé par le résultat.

## Installation

Deux voies possibles :

- **Avec l'exécutable autonome (recommandé)** : téléchargez `CorrecteurOrthographe.exe` depuis la page [Releases](https://github.com/G-Terrien/correcteur-orthographe/releases) du dépôt. Rien d'autre à installer : l'exécutable contient tout ce qu'il faut. Placez-le dans un dossier définitif (par ex. `C:\Outils`), puis passez à l'étape 3.
- **Avec le script et AutoHotkey** : suivez toutes les étapes ci-dessous.

### 1. Prérequis

- Un PC sous Windows.
- [AutoHotkey v2](https://www.autohotkey.com/) : téléchargez la version 2 depuis le site officiel, exécutez l'installateur, et acceptez les choix proposés (une seule fois).

### 2. Récupérer le script

- Téléchargez `CorrecteurOrthographe.ahk` depuis ce dépôt (bouton **Code** → **Download ZIP**, ou bouton de téléchargement du fichier).
- Placez-le dans un dossier définitif, par exemple `C:\Outils`. Évitez de le laisser dans le dossier Téléchargements.

### 3. Fournir la clé API

Deux possibilités :

- **Par fichier (recommandé)** : créez à côté du script un fichier `cle-api.txt` contenant uniquement votre clé API — une seule ligne, sans guillemets, sans espaces — enregistré de préférence en UTF-8.
- **Au premier usage** : si le fichier est absent ou vide, la première utilisation ouvre une boîte de dialogue où vous pouvez coller la clé ; elle est alors enregistrée automatiquement dans `cle-api.txt`.

La clé est lue au lancement. Si le fichier est absent ou vide, un message ou la boîte de saisie s'affichera à la première utilisation.

### 4. Lancer l'outil

- Double-cliquez sur `CorrecteurOrthographe.ahk` (ou sur `CorrecteurOrthographe.exe`) : une icône apparaît près de l'horloge ; l'outil est actif.
- **Vérifier que tout est bien chargé** : double-cliquez sur l'icône près de l'horloge — une fenêtre « État de l'outil » indique la version, si la clé API est chargée, le nombre de corrections du jour et l'emplacement du journal.

### 5. Lancer automatiquement au démarrage (facultatif)

- Touche Windows + R, tapez `shell:startup`, validez : le dossier de démarrage s'ouvre.
- Créez un raccourci vers le script (ou l'exécutable) dans ce dossier (clic droit sur le fichier → Envoyer vers → Bureau (créer un raccourci), puis coupez-collez le raccourci dans le dossier ouvert).

### 6. Clic droit sur les fichiers .txt (facultatif)

- Ouvrez `AjouterMenuContextuelFichiers.reg` dans le Bloc-notes et ajustez les deux chemins indiqués (emplacement d'AutoHotkey v2 et du script), puis enregistrez.
- Double-cliquez sur le fichier `.reg` et acceptez la fusion avec le registre.
- Une entrée « Corriger l'orthographe » apparaît au clic droit de l'Explorateur sur les fichiers `.txt`. Une copie de secours `.bak` est créée à chaque correction.
- Pour annuler : supprimez la clé `HKEY_CURRENT_USER\Software\Classes\txtfile\shell\CorrigerOrthographe` (touche Windows + R, `regedit`).

## Mode d'emploi

### Déclencheurs

| Action | Déclencheur |
|---|---|
| Menu complet | **Ctrl + clic droit** sur un texte sélectionné |
| Corriger l'orthographe | **Ctrl + Alt + C** |
| Reformuler | **Ctrl + Alt + R** |
| Annuler le dernier remplacement | **Ctrl + Alt + Z** |
| Statistiques du jour | **Ctrl + Alt + S** |
| Historique | **Ctrl + Alt + H** |
| Coller et corriger (presse-papiers) | **Ctrl + Alt + V** |
| État de l'outil | **Double-clic sur l'icône** près de l'horloge |

### Utilisation courante

1. Sélectionnez du texte dans n'importe quelle application (Bloc-notes, Word, messagerie, navigateur...).
2. Maintenez **Ctrl** et cliquez avec le **bouton droit** de la souris : un menu s'ouvre à l'emplacement du curseur.
3. Choisissez une action (voir la liste ci-dessous).
4. Après une à trois secondes, une **fenêtre d'aperçu** compare le texte original et le texte proposé. Le texte proposé y est modifiable ; cliquez sur « Appliquer » pour remplacer la sélection, ou « Annuler » (ou Échap) pour ne rien changer.
5. Le texte sélectionné est remplacé par le résultat.

Pour appliquer directement sans aperçu, réglez `PREVIEW := false` en haut du script.

### Actions du menu

| Catégorie | Actions |
|---|---|
| Correction | Corriger l'orthographe, Reformuler |
| Traduction | Détection auto (français ↔ anglais), anglais, français, allemand, espagnol |
| Style | Ton plus formel, Version plus concise, Version pédagogique, Version courriel |
| Autres | Résumer, Historique, Statistiques |

### Historique

- Chaque opération est archivée dans `JournalCorrections.txt`, à côté du script.
- **Ctrl + Alt + H** (ou l'entrée de menu « Historique ») affiche les 20 dernières opérations dans une fenêtre ; le bouton « Copier tout l'historique affiché » place le contenu dans le presse-papiers.
- Pour ne rien conserver, supprimez le fichier et commentez la ligne `Journaliser(...)`.

### Fermer l'outil

- Clic droit sur l'icône près de l'horloge, puis **Exit**.
- Ou Gestionnaire des tâches (Ctrl + Maj + Échap) : cherchez « AutoHotkey » (ou « CorrecteurOrthographe »), clic droit → Fin de tâche.
- Une fois fermé, les raccourcis ne réagissent plus ; double-cliquez à nouveau sur le script (ou l'exécutable) pour le réactiver.

## Fonctionnement interne

- Le texte sélectionné est copié, envoyé à l'API avec votre clé, puis le résultat remplace la sélection. Le presse-papiers est restauré après chaque opération.
- **Réessais automatiques** : en cas d'échec réseau ou d'erreur serveur, l'opération est tentée 3 fois (espacées de 2 secondes) ; en cas d'échec final, une fenêtre d'erreur s'affiche avec un bouton « Réessayer ».
- **Annulation** : Ctrl + Alt + Z utilise l'annulation native de l'application (Ctrl + Z), fiable dans la quasi-totalité des logiciels.
- **Modèles adaptés** : la correction, la traduction et le résumé utilisent un modèle rapide et économique ; la reformulation et les changements de style un modèle plus soigné. Modifiables en haut du script.
- **Encodage UTF-8 strict** : les accents sont préservés dans toutes les langues latines.
- L'usage est décompté des crédits de votre compte API (coût très faible par correction).
- À chaque mise à jour du dépôt, une nouvelle release est publiée automatiquement avec l'exécutable recompilé.

## Fichiers

| Fichier | Rôle |
|---|---|
| `CorrecteurOrthographe.exe` | Exécutable autonome (Releases) : aucun logiciel à installer |
| `CorrecteurOrthographe.ahk` | Le script principal (nécessite AutoHotkey v2) |
| `icone.ico` | Icône de l'outil dans la barre des tâches (placée à côté du script ou de l'exécutable) |
| `AjouterMenuContextuelFichiers.reg` | (Facultatif) Ajoute « Corriger l'orthographe » au clic droit de l'Explorateur sur les fichiers `.txt` |
| `actions.json` | Source partagée des actions (libellés, consignes, modèles) — lue en direct par la [version web](https://g-terrien.github.io/Tools/correcteur-orthographe.html) ; à maintenir en accord avec la table du script |
| `cle-api.txt` | Votre clé API (à créer vous-même, jamais versionné) |
| `JournalCorrections.txt` | Journal des corrections (créé automatiquement) |

## Sécurité et confidentialité

- `cle-api.txt` reste en clair : ne le partagez pas ; il est exclu de ce dépôt par `.gitignore`.
- Les textes corrigés transitent vers un service externe : n'envoyez jamais de données personnelles (élèves, collègues, courriers officiels).
- Si vous révoquez votre clé, mettez simplement `cle-api.txt` à jour puis relancez le script (la clé est lue au démarrage).
- Sur un poste professionnel, consultez la charte informatique de votre organisme et demandez l'accord du service informatique avant toute installation.
