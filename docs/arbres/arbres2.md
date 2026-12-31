# Arbre syntaxique 2 : priorite des expressions

## Algorithme


Algorithme TestPriorites
Variables
  a, b, c, d : Reel;
Debut
  a <- 2.0 + 3.0 * 4.0;
  b <- (2.0 + 3.0) * 4.0;
  c <- 10.0 / 2.0 - 3.0;
  d <- 10.0 / (2.0 - 3.0);
Fin


## Arbre syntaxique

### Affectation `a <- 2.0 + 3.0 * 4.0`

Programme
├── ALGORITHME
├── IDENTIFIANT (TestPriorites)
└── Corps
    ├── Variables
    │   └── Declarations
    │       └── Declaration
    │           ├── ListeIdentifiants
    │           │   ├── IDENTIFIANT (a)
    │           │   ├── VIRGULE
    │           │   ├── IDENTIFIANT (b)
    │           │   ├── VIRGULE
    │           │   ├── IDENTIFIANT (c)
    │           │   ├── VIRGULE
    │           │   └── IDENTIFIANT (d)
    │           ├── DEUX_POINTS
    │           ├── Type → TYPE_REEL
    │           └── POINT_VIRGULE
    ├── DEBUT
    ├── Instructions
    │   ├── Instruction
    │   │   ├── IDENTIFIANT (a)
    │   │   └── SuiteInstruction
    │   │       ├── AFFECTATION
    │   │       ├── Expression
    │   │       │   ├── Expression
    │   │       │   │   └── Terme → Facteur → REEL (2.0)
    │   │       │   ├── PLUS
    │   │       │   └── Terme
    │   │       │       ├── Terme → Facteur → REEL (3.0)
    │   │       │       ├── MULT
    │   │       │       └── Facteur → REEL (4.0)
    │   │       └── POINT_VIRGULE
    │   ├── Instruction
    │   │   ├── IDENTIFIANT (b)
    │   │   └── SuiteInstruction
    │   │       ├── AFFECTATION
    │   │       ├── Expression
    │   │       │   └── Terme
    │   │       │       ├── Terme
    │   │       │       │   └── Facteur
    │   │       │       │       ├── PAREN_OUVRANTE
    │   │       │       │       ├── Expression
    │   │       │       │       │   ├── Expression → Terme → Facteur → REEL (2.0)
    │   │       │       │       │   ├── PLUS
    │   │       │       │       │   └── Terme → Facteur → REEL (3.0)
    │   │       │       │       └── PAREN_FERMANTE
    │   │       │       ├── MULT
    │   │       │       └── Facteur → REEL (4.0)
    │   │       └── POINT_VIRGULE
    │   ├── Instruction
    │   │   ├── IDENTIFIANT (c)
    │   │   └── SuiteInstruction
    │   │       ├── AFFECTATION
    │   │       ├── Expression
    │   │       │   ├── Expression
    │   │       │   │   └── Terme
    │   │       │   │       ├── Terme → Facteur → REEL (10.0)
    │   │       │   │       ├── DIV
    │   │       │   │       └── Facteur → REEL (2.0)
    │   │       │   ├── MOINS
    │   │       │   └── Terme → Facteur → REEL (3.0)
    │   │       └── POINT_VIRGULE
    │   └── Instruction
    │       ├── IDENTIFIANT (d)
    │       └── SuiteInstruction
    │           ├── AFFECTATION
    │           ├── Expression
    │           │   └── Terme
    │           │       ├── Terme → Facteur → REEL (10.0)
    │           │       ├── DIV
    │           │       └── Facteur
    │           │           ├── PAREN_OUVRANTE
    │           │           ├── Expression
    │           │           │   ├── Expression → Terme → Facteur → REEL (2.0)
    │           │           │   ├── MOINS
    │           │           │   └── Terme → Facteur → REEL (3.0)
    │           │           └── PAREN_FERMANTE
    │           └── POINT_VIRGULE
    └── FIN

Les parenthèses imposent l'évaluation de `2.0 + 3.0` avant la multiplication.
