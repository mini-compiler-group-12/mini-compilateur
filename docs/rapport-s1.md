# Rapport — Semaine 1 : Analyse lexicale

| Champ | Valeur |
|---|---|
| **Module** | Langages formels et compilation |
| **Projet** | Projet 4 — Fonctions et procédures |
| **Groupe** | Groupe 4 |
| **Livrable** | S1 — Définition du langage et analyse lexicale |
| **Version** | `v0.1-lexique` |
| **Date** | 6 décembre |

---

## 1. Contexte et objectif

Ce rapport présente la première étape du mini-compilateur du **Groupe 4**, consacré au thème
**« Fonctions et procédures »**. La semaine 1 porte sur la **définition du langage** et
l'**analyse lexicale** : décrire l'alphabet, les mots-clés, les catégories de tokens et les
expressions régulières associées, puis réaliser un analyseur lexical (`src/lexer.l`) capable de
reconnaître ces tokens et de signaler tout caractère interdit, avec son numéro de ligne.

Le programme lit un fichier `.algo` (via l'entrée standard ou en argument) et affiche une ligne
par token, au format :

```
Ligne <n> : <TOKEN>(<lexème>)
```

---

## 2. Alphabet Σ

| Classe | Symboles |
|---|---|
| Lettres | `a-z`, `A-Z` |
| Chiffres | `0-9` |
| Souligné | `_` |
| Opérateurs | `+` `-` `*` `/` `<` |
| Séparateurs | `(` `)` `,` `;` `:` |
| Point décimal | `.` |
| Blancs | espace, tabulation `\t`, retour chariot `\r`, saut de ligne `\n` |

Σ = {a-z, A-Z, 0-9, _, +, -, *, /, <, (, ), `,`, ;, :, ., espace, `\t`, `\r`, `\n`}

Tout caractère hors de Σ (`@ # $ % & ! ? "` …) est un **caractère interdit** : il produit une
erreur lexicale accompagnée du numéro de ligne.

Le langage est **sensible à la casse** : `Fonction` est un mot-clé, tandis que `fonction` est un
identifiant.

---

## 3. Catégories de tokens

### 3.1 Mots-clés

Regex de la catégorie :
`Algorithme|Variables|Debut|Fin|Fonction|FinFonction|Procedure|FinProcedure|Retourner|Entier|Reel|Lire|Ecrire`

| Token | Lexème |
|---|---|
| `ALGORITHME` | `Algorithme` |
| `VARIABLES` | `Variables` |
| `DEBUT` | `Debut` |
| `FIN` | `Fin` |
| `FONCTION` | `Fonction` |
| `FIN_FONCTION` | `FinFonction` |
| `PROCEDURE` | `Procedure` |
| `FIN_PROCEDURE` | `FinProcedure` |
| `RETOURNER` | `Retourner` |
| `TYPE_ENTIER` | `Entier` |
| `TYPE_REEL` | `Reel` |
| `LIRE` | `Lire` |
| `ECRIRE` | `Ecrire` |

> Remarque : `FinFonction` et `FinProcedure` sont reconnus avant `Fin` grâce à la règle du
> **plus long préfixe**.

### 3.2 Identificateurs

Regex : `[a-zA-Z][a-zA-Z0-9_]*`

| Token | Exemples |
|---|---|
| `IDENTIFIANT` | `GestionNotes`, `Moyenne`, `Afficher`, `a`, `b`, `note`, `resultat`, `note1` |

### 3.3 Constantes

| Token | Regex | Exemples |
|---|---|---|
| `ENTIER` | `[0-9]+` | `0`, `12`, `16`, `2` |
| `REEL` | `[0-9]+\.[0-9]+` | `2.5`, `12.0`, `16.75` |

### 3.4 Opérateurs

| Token | Lexème |
|---|---|
| `AFFECTATION` | `<-` |
| `PLUS` | `+` |
| `MOINS` | `-` |
| `MULT` | `*` |
| `DIV` | `/` |

### 3.5 Séparateurs

| Token | Lexème |
|---|---|
| `PAREN_OUVRANTE` | `(` |
| `PAREN_FERMANTE` | `)` |
| `VIRGULE` | `,` |
| `POINT_VIRGULE` | `;` |
| `DEUX_POINTS` | `:` |

### 3.6 Éléments ignorés (aucun token produit)

| Élément | Regex | Action |
|---|---|---|
| Blancs | `[ \t\r]+` | ignorés |
| Saut de ligne | `\n` | incrémente le compteur de lignes |

---

## 4. Règles de reconnaissance

1. **Plus long préfixe d'abord** : `FinFonction` l'emporte sur `Fin` ; `Finale` est un
   `IDENTIFIANT`.
2. **Mots-clés avant `IDENTIFIANT`** dans `lexer.l` : à longueur égale, la première règle gagne.
3. **Règle `.` en dernier** : tout caractère restant est signalé comme interdit.
4. **Sensibilité à la casse** : seules les écritures exactes des mots-clés sont reconnues.

---

## 5. Automates finis déterministes

Convention : la flèche entrante désigne l'état initial ; le double cercle désigne un état final.
Toute transition non représentée mène à un état implicite de rejet (non dessiné).

### 5.1 Identifiant — `[a-zA-Z][a-zA-Z0-9_]*`

![Automate de l'identifiant](images/automate-identifiant.png)

| État | lettre | chiffre | `_` |
|---|---|---|---|
| **q0** (initial) | q1 | – | – |
| **q1** (final) | q1 | q1 | q1 |

Exemples : `note1` est accepté ; `1note` est rejeté (aucune transition de q0 sur un chiffre).

### 5.2 Entier et Réel — `[0-9]+` et `[0-9]+\.[0-9]+`

![Automate des entiers et réels](images/automate-entier-reel.png)

| État | chiffre | `.` |
|---|---|---|
| **q0** (initial) | q1 | – |
| **q1** (final : `ENTIER`) | q1 | q2 |
| q2 (non final) | q3 | – |
| **q3** (final : `REEL`) | q3 | – |

Exemples : `12` s'arrête en q1 (`ENTIER`) ; `2.5` s'arrête en q3 (`REEL`) ; `12.` s'arrête en
q2 (non final) et est rejeté.

### 5.3 Affectation — `<-`

![Automate de l'affectation](images/automate-affectation.png)

| État | `<` | `-` |
|---|---|---|
| **q0** (initial) | q1 | – |
| q1 (non final) | – | q2 |
| **q2** (final) | – | – |

Exemples : `<-` est accepté ; `<` seul s'arrête en q1 (non final) et est rejeté.

---

## 6. Implémentation du lexer

Le fichier `src/lexer.l` (Flex) implémente les règles ci-dessus :

- les **mots-clés** sont placés avant la règle des identifiants, garantissant leur priorité à
  longueur égale ;
- `REEL` est placé avant `ENTIER` ;
- la règle attrape-tout `.` est placée en dernier et déclenche le message
  `ERREUR LEXICALE : caractere interdit '…'` tout en incrémentant un compteur d'erreurs ;
- un compteur `nb_lignes` est incrémenté à chaque `\n` ;
- `main()` lit l'entrée standard (ou un fichier passé en argument) et renvoie le nombre d'erreurs
  comme **code de sortie** (0 = aucune erreur lexicale, non nul sinon).

---

## 7. Compilation et exécution

Installation (WSL2 / Ubuntu) :

```bash
sudo apt update
sudo apt install flex bison gcc make git
```

Compilation via le `Makefile` :

```bash
make            # équivaut à : flex -o lex.yy.c src/lexer.l ; gcc -Wall lex.yy.c -o lexer
```

Exécution :

```bash
./lexer < tests/valides/projet4.algo
```

---

## 8. Tests et résultats

Cinq fichiers de test sont fournis : trois valides et deux invalides.

| Fichier | Type | Résultat attendu | Code de sortie |
|---|---|---|---|
| `tests/valides/projet4.algo` | valide | tous les tokens reconnus | `0` |
| `tests/valides/tokens_simples.algo` | valide | tokens de `x <- 12 + 5;` et `Moyenne(12, 16)` | `0` |
| `tests/valides/reels.algo` | valide | `REEL` reconnus (`3.14`, `12.0`, `16.75`) | `0` |
| `tests/invalides/caractere_interdit.algo` | invalide | `@` et `#` signalés | `2` |
| `tests/invalides/operateur_incomplet.algo` | invalide | `<` seul signalé | `1` |

### 8.1 Reconnaissance des tokens (succès)

Commande : `./lexer < tests/valides/projet4.algo`

![Reconnaissance des tokens sur projet4.algo — extrait](images/capture-succes.png)

*Extrait : la sortie complète se poursuit jusqu'à `Ligne 15 : FIN(Fin)` avec un code de sortie 0.*

### 8.2 Caractère interdit (erreur)

Commande : `./lexer < tests/invalides/caractere_interdit.algo ; echo $?`

![Signalement des caractères interdits @ et #](images/capture-erreur.png)

Les caractères `@` (ligne 1) et `#` (ligne 2) sont correctement signalés comme
`ERREUR LEXICALE`, et le code de sortie vaut `2` (deux erreurs détectées).

---

## 9. Conclusion

L'analyseur lexical de la semaine 1 reconnaît l'ensemble des catégories de tokens du projet
(mots-clés, identifiants, constantes, opérateurs et séparateurs), gère correctement les
priorités de reconnaissance, compte les lignes et signale les caractères interdits avec un code
de sortie fiable. La démonstration exigée — reconnaissance des tokens et signalement d'un
caractère interdit est fournie en section 8.

---

## 10. Mise à jour S2 : Analyse syntaxique

La semaine 2 complète le travail réalisé en S1 par l'analyse syntaxique avec **Bison**. Le fichier
`src/parser.y` définit la grammaire du langage, tandis que `src/lexer.l` fournit les tokens à
l'analyseur syntaxique. L'intégration produit l'exécutable `compilateur`.

### 10.1 Grammaire mise en place

La grammaire couvre notamment :

- l'en-tête `Algorithme` suivi du nom du programme ;
- les sections facultatives de variables et de sous-programmes ;
- les fonctions avec paramètres, type de retour et mot-clé `FinFonction` ;
- les procédures avec paramètres et mot-clé `FinProcedure` ;
- les déclarations de variables ;
- les affectations, appels de sous-programmes, lectures, écritures et retours ;
- les expressions arithmétiques avec priorité des opérateurs.

La grammaire est vérifiée avec zéro conflit.

### 10.2 Compilation et exécution S2

Le `Makefile` compile désormais deux programmes :

- `lexer` : affichage autonome des tokens ;
- `compilateur` : analyse lexicale puis analyse syntaxique.

```bash
make
./compilateur tests/valides/projet4.algo
```

En cas de succès, le compilateur affiche :

```text
Analyse lexicale : OK
Analyse syntaxique : OK
```

En cas d'erreur, il indique l'état de chaque analyse et renvoie un code différent de zéro.

### 10.3 Tests syntaxiques

Les nouveaux fichiers invalides permettent de vérifier les principales erreurs de grammaire :

| Fichier | Erreur vérifiée |
|---|---|
| `tests/invalides/syn_fin_fonction_manquant.algo` | FinFonction manquant |
| `tests/invalides/syn_fin_manquant.algo` | Fin manquant |
| `tests/invalides/syn_param_sans_type.algo` | Paramètre sans type |
| `tests/invalides/syn_paren_manquante.algo` | Parenthèse fermante manquante |
| `tests/invalides/syn_pv_manquant.algo` | Point-virgule manquant |

À ce stade, le compilateur effectue les analyses lexicale et syntaxique. Les contrôles sémantiques,
tels que les types, les déclarations ou la portée des variables, sont prévus pour la S3.

