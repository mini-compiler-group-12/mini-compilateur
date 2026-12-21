# Mini compilateur : Projet 4 - Fonctions et procédures

Mini-compilateur de vérification d'algorithmes en pseudo-code, réalisé dans le cadre du module
**Langages formels et compilation**.

- **Thème** : Projet 4 - Fonctions et procédures
- **Groupe** : Groupe 4
- **État actuel** : S2 terminé - analyse lexicale et analyse syntaxique

Le projet suit l'architecture classique :
`.algo → Flex → tokens → Bison → syntaxe → contrôles sémantiques → VALIDE / INVALIDE`.

---

## Prérequis

Environnement Linux (WSL2 / Ubuntu recommandé) avec :

- `flex` (analyseur lexical)
- `bison` (analyseur syntaxique)
- `gcc` (compilation C)
- `make` (automatisation)
- `git` (versionnement)

```bash
sudo apt update
sudo apt install flex bison gcc make git
```

---

## Arborescence du dépôt

```text
mini-compilateur/
  src/
    lexer.l            Analyseur lexical (Flex)
    parser.y           Grammaire et analyseur syntaxique (Bison)
  tests/
    valides/           Programmes corrects (.algo)
    invalides/         Programmes avec erreurs (.algo)
  docs/
    rapport-s1.md      Rapport S1 : analyse lexicale
    rapport-s2.md      Rapport S2 : analyse syntaxique
    images/            Automates et captures d'écran
  Makefile             Automatisation de la compilation
  README.md            Ce guide
```

---

## Compilation

Via le `Makefile` :

```bash
make
```

Cette commande génère :

- `parser.tab.c` et `parser.tab.h` à partir de `src/parser.y`
- `lex.yy.c` à partir de `src/lexer.l`
- `lexer`, le démonstrateur lexical autonome
- `compilateur`, l'intégration Flex/Bison

Équivalents manuels :

```bash
bison -d src/parser.y
flex -o lex.yy.c src/lexer.l
gcc -Wall parser.tab.c lex.yy.c -o compilateur
```

Pour compiler uniquement le lexer autonome :

```bash
flex -o lex.yy.c src/lexer.l
gcc -Wall -DLEXER_STANDALONE lex.yy.c -o lexer
```

---

## Utilisation

Le compilateur accepte un fichier `.algo` en argument. Il peut aussi lire l'entrée standard :

```bash
./compilateur tests/valides/projet4.algo
./compilateur < tests/valides/test_minimal.algo
```

En cas de succès :

```text
Analyse lexicale : OK
Analyse syntaxique : OK
```

En cas d'erreur lexicale ou syntaxique :

```text
Analyse lexicale : ECHEC (n erreur(s))
Analyse syntaxique : ECHEC
```

Les erreurs lexicales indiquent aussi la ligne concernée, par exemple :

```text
Ligne 3 : ERREUR LEXICALE : caractere interdit '@'
```

Les erreurs syntaxiques sont affichées depuis Bison, par exemple :

```text
Ligne 5 : Erreur syntaxique : syntax error
```

Le lexer peut être utilisé séparément pour afficher les tokens :

```bash
./lexer tests/valides/projet4.algo
echo 'x <- 12 + 5;' | ./lexer
```

Format de sortie du lexer :

```text
Ligne <n> : <TOKEN>(<lexème>)
```

Exemple :

```text
Ligne 1 : IDENTIFIANT(x)
Ligne 1 : AFFECTATION(<-)
Ligne 1 : ENTIER(12)
Ligne 1 : PLUS(+)
Ligne 1 : ENTIER(5)
Ligne 1 : POINT_VIRGULE(;)
```

### Codes de sortie

| Programme | Code `0` | Code `> 0` |
|---|---|---|
| `compilateur` | Analyse lexicale et syntaxique réussies | Erreur détectée |
| `lexer` autonome | Aucune erreur lexicale | Nombre d'erreurs lexicales détectées |

---

## Tests

### Programmes valides

| Fichier | Commentaire |
|---|---|
| `tests/valides/projet4.algo` | Exemple complet : fonctions, procédure, variables et appels |
| `tests/valides/test_minimal.algo` | Structure minimale avec un algorithme vide |
| `tests/valides/tokens_simples.algo` | Affectations et expressions simples |
| `tests/valides/reels.algo` | Déclaration et utilisation de nombres réels |

### Programmes invalides

| Fichier | Erreur testée |
|---|---|
| `tests/invalides/caractere_interdit.algo` | Caractères lexicaux interdits |
| `tests/invalides/operateur_incomplet.algo` | Opérateur incomplet |
| `tests/invalides/syn_fin_fonction_manquant.algo` | Mot-clé `FinFonction` absent |
| `tests/invalides/syn_fin_manquant.algo` | Mot-clé `Fin` absent |
| `tests/invalides/syn_param_sans_type.algo` | Paramètre sans type |
| `tests/invalides/syn_paren_manquante.algo` | Parenthèse fermante absente |
| `tests/invalides/syn_pv_manquant.algo` | Point-virgule absent |

Exécution d'un test avec vérification du code de sortie :

```bash
./compilateur tests/valides/projet4.algo
echo $?  # 0 si l'analyse réussit

./compilateur tests/invalides/syn_pv_manquant.algo
echo $?  # 1 si une erreur est détectée
```

---

## Nettoyage

```bash
make clean
```

Cette commande supprime les sources générées par Flex/Bison ainsi que les binaires `lexer` et `compilateur`.

---

## Feuille de route

| Étape | Contenu | État |
|---|---|---|
| **S1** | Alphabet, tokens, expressions régulières, automates, `lexer.l` | Terminé (`v0.1-lexique`) |
| **S2** | Grammaire BNF, `parser.y` (Bison), intégration Flex/Bison | Terminé (`v0.2-syntaxe`) |
| **S3** | Table des symboles, contrôles sémantiques, tests complets | À venir (`v1.0-final`) |

> Remarque : en S2, l'analyse s'arrête aux vérifications lexicale et syntaxique. Les contrôles sémantiques,
> comme la vérification des types ou des déclarations, seront ajoutés en S3.

---
