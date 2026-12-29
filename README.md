# Correcteur d'orthographe (clé API)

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

### 3. Créer le fichier de clé API

- Dans le même dossier que le script, créez un fichier texte nommé `cle-api.txt`.
- Ouvrez-le dans le Bloc-notes et collez-y uniquement votre clé API : une seule ligne, sans guillemets, sans espaces.
- Enregistrez, de préférence en encodage UTF-8 (Bloc-notes : Fichier → Enregistrer sous → encodage UTF-8).

Le script lit ce fichier au lancement. S'il est absent ou vide, un message d'erreur s'affichera à la première utilisation.

### 4. Lancer l'outil

- Double-cliquez sur `CorrecteurOrthographe.ahk` : une icône « H » verte apparaît près de l'horloge ; l'outil est actif.

### 5. Lancer automatiquement au démarrage (facultatif)

- Touche Windows + R, tapez `shell:startup`, validez : le dossier de démarrage s'ouvre.
- Créez un raccourci vers `CorrecteurOrthographe.ahk` dans ce dossier (clic droit sur le fichier → Envoyer vers → Bureau (créer un raccourci), puis coupez-collez le raccourci dans le dossier ouvert).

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

### Utilisation courante

1. Sélectionnez du texte dans n'importe quelle application (Bloc-notes, Word, messagerie, navigateur...).
2. Maintenez **Ctrl** et cliquez avec le **bouton droit** de la souris : un menu s'ouvre à l'emplacement du curseur.
3. Choisissez une action : corriger l'orthographe, reformuler, traduire en anglais ou en français, ton plus formel, version plus concise, résumer, statistiques.
4. Après une à trois secondes, une **fenêtre d'aperçu** compare le texte original et le texte proposé. Le texte proposé y est modifiable ; cliquez sur « Appliquer » pour remplacer la sélection, ou « Annuler » (ou Échap) pour ne rien changer.
5. Le texte sélectionné est remplacé par le résultat.

Pour appliquer directement sans aperçu, réglez `PREVIEW := false` en haut du script.

### Fermer l'outil

- Clic droit sur l'icône « H » près de l'horloge, puis **Exit**.
- Ou Gestionnaire des tâches (Ctrl + Maj + Échap) : cherchez « AutoHotkey », clic droit → Fin de tâche.
- Une fois fermé, les raccourcis ne réagissent plus ; double-cliquez à nouveau sur le script pour le réactiver.

## Fonctionnement interne

- Le texte sélectionné est copié, envoyé à l'API avec votre clé, puis le résultat remplace la sélection. Le presse-papiers est restauré après chaque opération.
- **Journal local** : chaque opération est archivée dans `JournalCorrections.txt`, à côté du script. Supprimez ce fichier, ou commentez la ligne `Journaliser(...)`, pour ne rien conserver.
- **Annulation** : Ctrl + Alt + Z utilise l'annulation native de l'application (Ctrl + Z), fiable dans la quasi-totalité des logiciels.
- **Modèles adaptés** : la correction, la traduction et le résumé utilisent un modèle rapide et économique ; la reformulation et le changement de ton un modèle plus soigné. Modifiables en haut du script.
- **Encodage UTF-8 strict** : les accents sont préservés dans toutes les langues latines.
- L'usage est décompté des crédits de votre compte API (coût très faible par correction).
- En cas d'erreur (clé invalide, absence de réseau), un message s'affiche brièvement près de l'horloge.

## Fichiers

| Fichier | Rôle |
|---|---|
| `CorrecteurOrthographe.exe` | Exécutable autonome (Releases) : aucun logiciel à installer |
| `CorrecteurOrthographe.ahk` | Le script principal (nécessite AutoHotkey v2) |
| `AjouterMenuContextuelFichiers.reg` | (Facultatif) Ajoute « Corriger l'orthographe » au clic droit de l'Explorateur sur les fichiers `.txt` |
| `cle-api.txt` | Votre clé API (à créer vous-même, jamais versionné) |
| `JournalCorrections.txt` | Journal des corrections (créé automatiquement) |

## Sécurité et confidentialité

- `cle-api.txt` reste en clair : ne le partagez pas ; il est exclu de ce dépôt par `.gitignore`.
- Les textes corrigés transitent vers un service externe : n'envoyez jamais de données personnelles (élèves, collègues, courriers officiels).
- Si vous révoquez votre clé, mettez simplement `cle-api.txt` à jour puis relancez le script (la clé est lue au démarrage).
- Sur un poste professionnel, consultez la charte informatique de votre organisme et demandez l'accord du service informatique avant toute installation.
