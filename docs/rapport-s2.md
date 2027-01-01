# Rapport — Semaine 2 : Analyse syntaxique

| Champ | Valeur |
|---|---|
| **Module** | Langages formels et compilation |
| **Projet** | Projet 4 — Fonctions et procédures |
| **Groupe** | Groupe 4 |
| **Livrable** | S2 — Analyse syntaxique |
| **Version** | `v0.2-syntaxe` |

---

## 1. Contexte et objectif

Ce rapport décrit la deuxième étape du mini-compilateur : l'analyse syntaxique des programmes
du langage algorithmique défini en S1. Elle vérifie que la suite de tokens produite par l'analyseur
lexical respecte la grammaire du langage. La spécification des tokens et l'analyse lexicale restent
décrites dans [rapport-s1.md](rapport-s1.md).

L'analyseur est généré par **Bison** à partir de `src/parser.y`. Le lexer Flex de `src/lexer.l`
fournit les tokens à Bison lorsque celui-ci les demande. L'intégration des deux composants est
compilée dans l'exécutable `compilateur`.

Cette étape vérifie la structure grammaticale seulement. Elle ne vérifie pas, par exemple, qu'une
variable a été déclarée ou que les types d'une expression sont compatibles ; ces contrôles
sémantiques sont hors du périmètre de S2.

## 2. Grammaire

La grammaire ci-dessous résume les productions de `src/parser.y`. Les noms en majuscules sont les
tokens renvoyés par le lexer ; `ε` désigne une production vide.

```text
Programme          → ALGORITHME IDENTIFIANT Sections DEBUT Instructions FIN
Sections            → Sections Section | ε
Section             → SousProgramme | SectionVariables
SectionVariables    → VARIABLES Declarations

SousProgramme       → Fonction | Procedure
Fonction            → FONCTION IDENTIFIANT ( Params ) : Type
                      DEBUT Instructions FIN_FONCTION
Procedure           → PROCEDURE IDENTIFIANT ( Params )
                      DEBUT Instructions FIN_PROCEDURE
Params              → ListeParams | ε
ListeParams         → Param , ListeParams | Param
Param               → IDENTIFIANT : Type
Type                → TYPE_ENTIER | TYPE_REEL

Declarations        → Declaration Declarations | ε
Declaration         → ListeIdentifiants : Type ;
ListeIdentifiants   → IDENTIFIANT , ListeIdentifiants | IDENTIFIANT

Instructions        → Instruction Instructions | ε
Instruction         → IDENTIFIANT SuiteInstruction
                    | LireInst | EcrireInst | RetournerInst
SuiteInstruction    → <- Expression ;
                    | ( Arguments ) ;
LireInst            → LIRE ( IDENTIFIANT ) ;
EcrireInst          → ECRIRE ( Expression ) ;
                    | ECRIRE ( CHAINE ) ;
RetournerInst       → RETOURNER Expression ;

Arguments           → ListeArgs | ε
ListeArgs           → Expression , ListeArgs | Expression
Expression          → Expression + Terme
                    | Expression - Terme | Terme
Terme               → Terme * Facteur | Terme / Facteur | Facteur
Facteur             → ( Expression ) | AppelFonction
                    | IDENTIFIANT | ENTIER | REEL
AppelFonction       → IDENTIFIANT ( Arguments )
```

La notation `( ... )` dans les productions de fonction et de procédure représente les tokens
`PAREN_OUVRANTE` et `PAREN_FERMANTE`. Les symboles `+`, `-`, `*`, `/`, `<-`, `,`, `:`, et `;`
correspondent respectivement aux tokens déclarés dans le lexer.

### 2.1 Structures reconnues

- Un programme commence par `Algorithme` et un identifiant, contient zéro ou plusieurs sections,
  puis son bloc principal `Debut ... Fin`.
- Les sections peuvent déclarer des variables et définir des fonctions ou des procédures.
- Une fonction peut déclarer des paramètres typés ; elle déclare un type de retour et un corps
  terminé par `FinFonction`. Une procédure peut également déclarer des paramètres et se termine
  par `FinProcedure`.
- Les déclarations peuvent associer plusieurs identifiants à un même type (`Entier` ou `Reel`).
- Les instructions reconnues sont les affectations, les appels de procédure, `Lire`, `Ecrire` et
  `Retourner`.
- Les expressions comprennent les constantes entières et réelles, les identifiants, les appels
  de fonction, les parenthèses et les quatre opérations arithmétiques.

## 3. Priorité des opérateurs

Les déclarations Bison `%left PLUS MOINS` et `%left MULT DIV` rendent les opérateurs associatifs à
gauche. La seconde ligne ayant une priorité supérieure à la première, la multiplication et la
division sont évaluées syntaxiquement avant l'addition et la soustraction. Les parenthèses
permettent de grouper explicitement une expression.

Ainsi, la structure de `a + b * 2` est `a + (b * 2)`, tandis que `a - b - c` est associée comme
`(a - b) - c`.

### 3.1 Prise en charge des chaînes de caractères

Le lexer reconnaît les chaînes entre guillemets doubles (`"..."`) et simples (`'...'`) :

- `\"[^"\n]*\"` → `CHAINE`
- `\'[^'\n]*\'` → `CHAINE`

Les chaînes non fermées déclenchent une erreur lexicale :
- `\"[^"\n]*` → `ERREUR LEXICALE : chaine non fermee`
- `\'[^'\n]*` → `ERREUR LEXICALE : chaine non fermee`

Les motifs du lexer n'interprètent pas de séquences d'échappement : le guillemet correspondant
au délimiteur ne peut pas apparaître dans le contenu de la chaîne.

Dans le parser, `CHAINE` est accepté uniquement dans la variante chaîne de `EcrireInst` :

```text
EcrireInst → ECRIRE PAREN_OUVRANTE Expression PAREN_FERMANTE POINT_VIRGULE
            | ECRIRE PAREN_OUVRANTE CHAINE PAREN_FERMANTE POINT_VIRGULE
```

Ce choix évite qu’on puisse affecter une chaîne à une variable numérique (ex: `x <- "bonjour";` est rejeté syntaxiquement).

## 4. Gestion des erreurs

Si Bison ne peut pas poursuivre une dérivation conforme à la grammaire, la fonction `yyerror`
définie dans `src/parser.y` affiche un message contenant la ligne courante, par exemple :

```text
Ligne 5 : Erreur syntaxique : syntax error
```

La ligne provient du compteur partagé avec le lexer. Le message utilise le diagnostic générique de
Bison ; l'analyseur n'effectue pas de récupération afin de signaler plusieurs erreurs syntaxiques
dans un même passage.

Les erreurs lexicales restent distinctes : elles sont détectées par `src/lexer.l`. L'exécutable
`compilateur` affiche l'état lexical et syntaxique et renvoie un code de sortie non nul si une
erreur est détectée.

## 5. Compilation et exécution

Depuis la racine du dépôt, `make` génère les sources Bison et Flex, puis construit `compilateur`
(ainsi que le lexer autonome `lexer`).

```bash
make
./compilateur tests/valides/projet4.algo
```

Le compilateur peut aussi lire un programme depuis l'entrée standard :

```bash
./compilateur < tests/valides/test_minimal.algo
```

En cas d'analyse réussie, la sortie est :

```text
Analyse lexicale : OK
Analyse syntaxique : OK
```

## 6. Tests de syntaxe

Les fichiers suivants, dans `tests/invalides/`, ciblent des erreurs de structure grammaticale :

| Fichier | Erreur testée |
|---|---|
| `syn_fin_fonction_manquant.algo` | Marqueur de fin de fonction `FinFonction` absent |
| `syn_fin_manquant.algo` | Marqueur de fin de programme `Fin` absent |
| `syn_param_sans_type.algo` | Type manquant après le nom d'un paramètre |
| `syn_paren_manquante.algo` | Parenthèse fermante manquante dans une expression |
| `syn_pv_manquant.algo` | Point-virgule manquant après une affectation |

Les programmes valides disponibles dans `tests/valides/` couvrent notamment un programme minimal,
les expressions simples, les réels et l'exemple avec fonctions et procédures. Les fichiers
`caractere_interdit.algo` et `operateur_incomplet.algo` ciblent pour leur part le comportement
lexical, décrit dans le rapport S1.

## 7. Conclusion

La S2 ajoute à l'analyse lexicale une vérification grammaticale réalisée par Bison. Le compilateur
reconnaît la structure des programmes, les déclarations, les fonctions et procédures, les
instructions et les expressions avec priorité arithmétique. Le contrôle des déclarations, des
types et de la portée des identifiants reste à réaliser dans l'étape sémantique suivante.
