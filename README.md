# Mini-compilateur — Projet 4 : Fonctions et procédures

Mini-compilateur de vérification d'algorithmes en pseudo-code, réalisé dans le cadre du module
**Langages formels et compilation**.

- **Thème** : Projet 4 — Fonctions et procédures
- **Groupe** : Groupe 4
- **État actuel** : S1 terminé — analyse lexicale (`v0.1-lexique`)

Le projet suit l'architecture classique :
`.algo → Flex → tokens → Bison → syntaxe → contrôles sémantiques → VALIDE / INVALIDE`.

---

## Prérequis

Environnement Linux (WSL2 / Ubuntu recommandé) avec :

- `flex` (analyseur lexical)
- `bison` (analyseur syntaxique, prévu en S2)
- `gcc` (compilation C)
- `make` (automatisation)
- `git` (versionnement)

```bash
sudo apt update
sudo apt install flex bison gcc make git
```

---

## Arborescence du dépôt

```
mini-compilateur/
  src/
    lexer.l            Analyseur lexical (Flex)
  tests/
    valides/           Programmes corrects (.algo)
    invalides/         Programmes avec erreurs (.algo)
  docs/
    rapport-s1.md      Rapport de la semaine 1
    images/            Automates et captures d'écran
  Makefile             Automatisation de la compilation
  README.md            Ce guide
```

---

## Compilation

Via le `Makefile` (recommandé) :

```bash
make
```

Équivalent manuel :

```bash
flex -o lex.yy.c src/lexer.l
gcc -Wall lex.yy.c -o lexer
```

L'exécutable produit est `./lexer`.

---

## Utilisation

Le lexer lit un fichier `.algo` via l'entrée standard ou en argument :

```bash
# Entrée standard
./lexer < tests/valides/projet4.algo

# Argument fichier
./lexer tests/valides/projet4.algo

# Démonstration rapide
echo 'x <- 12 + 5;' | ./lexer
```

### Format de sortie

Une ligne par token :

```
Ligne <n> : <TOKEN>(<lexème>)
```

Exemple :

```
Ligne 1 : IDENTIFIANT(x)
Ligne 1 : AFFECTATION(<-)
Ligne 1 : ENTIER(12)
Ligne 1 : PLUS(+)
Ligne 1 : ENTIER(5)
Ligne 1 : POINT_VIRGULE(;)
```

En cas de caractère interdit :

```
Ligne 3 : ERREUR LEXICALE : caractere interdit '@'
```

### Codes de sortie

| Code | Signification |
|---|---|
| `0` | Aucune erreur lexicale |
| `> 0` | Nombre d'erreurs lexicales détectées |

---

## Tests

| Fichier | Type | Résultat attendu |
|---|---|---|
| `tests/valides/projet4.algo` | valide | tokens reconnus, sortie `0` |
| `tests/valides/tokens_simples.algo` | valide | tokens reconnus, sortie `0` |
| `tests/valides/reels.algo` | valide | `REEL` reconnus, sortie `0` |
| `tests/invalides/caractere_interdit.algo` | invalide | `@` et `#` signalés, sortie `2` |
| `tests/invalides/operateur_incomplet.algo` | invalide | `<` seul signalé, sortie `1` |

Exécution d'un test et vérification du code de sortie :

```bash
./lexer < tests/invalides/caractere_interdit.algo ; echo $?
```

---

## Nettoyage

```bash
make clean      # supprime lex.yy.c et le binaire lexer
```

---

## Feuille de route

| Étape | Contenu | État |
|---|---|---|
| **S1** | Alphabet, tokens, expressions régulières, automates, `lexer.l` | Terminé (`v0.1-lexique`) |
| **S2** | Grammaire BNF, `parser.y` (Bison), intégration Flex/Bison | À venir (`v0.2-syntaxe`) |
| **S3** | Table des symboles, contrôles sémantiques, tests complets | À venir (`v1.0-final`) |

> Remarque : en S1, le lexer est en **mode démonstration** (il affiche les tokens). En S2, il sera
> modifié pour `#include "parser.tab.h"` et **retourner** les tokens à Bison.
