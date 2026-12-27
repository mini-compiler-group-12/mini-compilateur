# Arbre syntaxique 3 : fonctions et procedures

## Algorithme

Algorithme GestionNotes
Fonction Moyenne(a : Reel, b : Reel) : Reel
Debut
 Retourner (a + b) / 2;
FinFonction
Procedure Afficher(note : Reel)
Debut
 Ecrire(note);
FinProcedure
Variables
 resultat : Reel;
Debut
 resultat <- Moyenne(12, 16);
 Afficher(resultat);
Fin


## Arbre syntaxique

Programme
├── ALGORITHME
├── IDENTIFIANT (GestionNotes)
└── Corps
    ├── SousProgrammes
    │   ├── SousProgramme
    │   │   └── Fonction
    │   │       ├── FONCTION
    │   │       ├── IDENTIFIANT (Moyenne)
    │   │       ├── PAREN_OUVRANTE
    │   │       ├── Params
    │   │       │   └── ListeParams
    │   │       │       ├── Param
    │   │       │       │   ├── IDENTIFIANT (a)
    │   │       │       │   ├── DEUX_POINTS
    │   │       │       │   └── Type → TYPE_REEL
    │   │       │       ├── VIRGULE
    │   │       │       └── Param
    │   │       │           ├── IDENTIFIANT (b)
    │   │       │           ├── DEUX_POINTS
    │   │       │           └── Type → TYPE_REEL
    │   │       ├── PAREN_FERMANTE
    │   │       ├── DEUX_POINTS
    │   │       ├── Type → TYPE_REEL
    │   │       ├── DEBUT
    │   │       ├── Instructions
    │   │       │   └── Instruction
    │   │       │       └── RetournerInst
    │   │       │           ├── RETOURNER
    │   │       │           ├── Expression
    │   │       │           │   ├── Expression
    │   │       │           │   │   └── Terme
    │   │       │           │   │       └── Facteur
    │   │       │           │   │           ├── PAREN_OUVRANTE
    │   │       │           │   │           ├── Expression
    │   │       │           │   │           │   ├── Expression
    │   │       │           │   │           │   │   └── Terme → Facteur → IDENTIFIANT (a)
    │   │       │           │   │           │   ├── PLUS
    │   │       │           │   │           │   └── Terme → Facteur → IDENTIFIANT (b)
    │   │       │           │   │           └── PAREN_FERMANTE
    │   │       │           │   ├── DIV
    │   │       │           │   └── Terme → Facteur → ENTIER (2)
    │   │       │           └── POINT_VIRGULE
    │   │       └── FIN_FONCTION
    │   └── SousProgramme
    │       └── Procedure
    │           ├── PROCEDURE
    │           ├── IDENTIFIANT (Afficher)
    │           ├── PAREN_OUVRANTE
    │           ├── Params
    │           │   └── ListeParams
    │           │       └── Param
    │           │           ├── IDENTIFIANT (note)
    │           │           ├── DEUX_POINTS
    │           │           └── Type → TYPE_REEL
    │           ├── PAREN_FERMANTE
    │           ├── DEBUT
    │           ├── Instructions
    │           │   └── Instruction
    │           │       └── EcrireInst
    │           │           ├── ECRIRE
    │           │           ├── PAREN_OUVRANTE
    │           │           ├── Expression → Terme → Facteur → IDENTIFIANT (note)
    │           │           ├── PAREN_FERMANTE
    │           │           └── POINT_VIRGULE
    │           └── FIN_PROCEDURE
    ├── Variables
    │   └── Declarations
    │       └── Declaration
    │           ├── ListeIdentifiants
    │           │   └── IDENTIFIANT (resultat)
    │           ├── DEUX_POINTS
    │           ├── Type → TYPE_REEL
    │           └── POINT_VIRGULE
    ├── DEBUT
    ├── Instructions
    │   ├── Instruction
    │   │   ├── IDENTIFIANT (resultat)
    │   │   └── SuiteInstruction
    │   │       ├── AFFECTATION
    │   │       ├── Expression
    │   │       │   └── Terme → Facteur → AppelFonction
    │   │       │       ├── IDENTIFIANT (Moyenne)
    │   │       │       ├── PAREN_OUVRANTE
    │   │       │       ├── Arguments
    │   │       │       │   └── ListeArgs
    │   │       │       │       ├── Expression → Terme → Facteur → ENTIER (12)
    │   │       │       │       ├── VIRGULE
    │   │       │       │       └── Expression → Terme → Facteur → ENTIER (16)
    │   │       │       └── PAREN_FERMANTE
    │   │       └── POINT_VIRGULE
    │   └── Instruction
    │       ├── IDENTIFIANT (Afficher)
    │       └── SuiteInstruction
    │           ├── PAREN_OUVRANTE
    │           ├── Arguments
    │           │   └── ListeArgs
    │           │       └── Expression → Terme → Facteur → IDENTIFIANT (resultat)
    │           ├── PAREN_FERMANTE
    │           └── POINT_VIRGULE
    └── FIN