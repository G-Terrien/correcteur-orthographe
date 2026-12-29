# Correcteur Mistral

Outil Windows de correction d'orthographe et de reformulation, relié à l'API Mistral. Sélectionnez du texte dans n'importe quelle application, déclenchez l'outil, et le texte est remplacé par le résultat.

## Installation

1. Installez [AutoHotkey v2](https://www.autohotkey.com/) (une seule fois).
2. Téléchargez `CorrecteurMistral.ahk` et placez-le dans un dossier définitif (par ex. `C:\Outils`).
3. Créez à côté du script un fichier `cle-api.txt` contenant uniquement votre clé API Mistral ([console.mistral.ai](https://console.mistral.ai/)), une seule ligne, sans guillemets.
4. Double-cliquez sur `CorrecteurMistral.ahk` : l'icône « H » apparaît près de l'horloge.
5. (Facultatif) Pour un lancement automatique : touche Windows + R, tapez `shell:startup`, et placez un raccourci vers le script dans le dossier ouvert.

## Utilisation

| Action | Déclencheur |
|---|---|
| Menu complet | **Ctrl + clic droit** sur un texte sélectionné |
| Corriger l'orthographe | **Ctrl + Alt + C** |
| Reformuler | **Ctrl + Alt + R** |
| Annuler le dernier remplacement | **Ctrl + Alt + Z** |
| Statistiques du jour | **Ctrl + Alt + S** |

Le menu propose : correction, reformulation, traduction (anglais/français), ton plus formel, version plus concise, résumé, statistiques.

## Fonctionnement

- Le texte sélectionné est copié, envoyé à l'API Mistral, puis le résultat remplace la sélection.
- Un **aperçu avant remplacement** s'affiche par défaut ; le texte proposé y est modifiable. Pour l'appliquer directement, réglez `PREVIEW := false` en haut du script.
- **Journal local** : chaque opération est archivée dans `JournalCorrections.txt` (à côté du script). Supprimez le fichier ou la ligne `Journaliser(...)` pour ne rien conserver.
- **Modèles adaptés** : `mistral-small-latest` pour la correction, la traduction et le résumé ; `mistral-large-latest` pour la reformulation et le changement de ton. Modifiables en haut du script.
- **Annulation** : Ctrl + Alt + Z utilise l'annulation native de l'application (Ctrl + Z).
- L'encodage est strictement UTF-8 : les accents sont préservés.
- L'usage est décompté des crédits API de votre compte Mistral (coût très faible par correction).

## Fichiers

| Fichier | Rôle |
|---|---|
| `CorrecteurMistral.ahk` | Le script principal |
| `AjouterMenuContextuelFichiers.reg` | (Facultatif) Ajoute « Corriger avec Mistral » au clic droit de l'Explorateur sur les fichiers `.txt` |

## Clic droit sur les fichiers .txt (facultatif)

Ouvrez `AjouterMenuContextuelFichiers.reg` dans le Bloc-notes, ajustez les deux chemins indiqués (AutoHotkey v2 et le script), puis double-cliquez pour fusionner. Cette opération écrit dans le registre Windows.

## Sécurité et confidentialité

- `cle-api.txt` reste en clair : ne le partagez pas et ne versionnez pas ce fichier (il est exclu par `.gitignore`).
- Les textes corrigés transitent vers un service externe : n'envoyez jamais de données personnelles (élèves, collègues).
- Fermer l'outil : clic droit sur l'icône « H » près de l'horloge, puis « Exit ».
