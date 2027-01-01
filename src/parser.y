%{
#include <stdio.h>
#include <stdlib.h>

extern int nb_lignes;
extern int nb_erreurs;
extern FILE *yyin;
extern int yylex(void);

void yyerror(const char *s);
%}

%union {
    char *chaine;
    int entier;
    double reel;
}

%token ALGORITHME FONCTION FIN_FONCTION PROCEDURE FIN_PROCEDURE
%token VARIABLES DEBUT FIN RETOURNER LIRE ECRIRE
%token TYPE_ENTIER TYPE_REEL
%token <chaine> IDENTIFIANT
%token <chaine> CHAINE
%token <entier> ENTIER
%token <reel> REEL
%token AFFECTATION PLUS MOINS MULT DIV
%token PAREN_OUVRANTE PAREN_FERMANTE VIRGULE DEUX_POINTS POINT_VIRGULE

%left PLUS MOINS /* Associativité à gauche*/
%left MULT DIV  /* plus prioritaire */

%start Programme

%%

/* RÈGLES DE GRAMMAIRE */

Programme : ALGORITHME IDENTIFIANT Sections DEBUT Instructions FIN
          ;

Sections : Sections Section
         | /* vide */
         ;

Section : SousProgramme
        | SectionVariables
        ;

SectionVariables : VARIABLES Declarations
                 ;

/* --- Sous-programmes --- */

SousProgramme : Fonction
              | Procedure
              ;

Fonction : FONCTION IDENTIFIANT PAREN_OUVRANTE Params PAREN_FERMANTE DEUX_POINTS Type DEBUT Instructions FIN_FONCTION
         ;

Procedure : PROCEDURE IDENTIFIANT PAREN_OUVRANTE Params PAREN_FERMANTE DEBUT Instructions FIN_PROCEDURE
          ;

Params : ListeParams
       | /* vide */
       ;

ListeParams : Param VIRGULE ListeParams
            | Param
            ;

Param : IDENTIFIANT DEUX_POINTS Type
      ;

Type : TYPE_ENTIER
     | TYPE_REEL
     ;

/* --- Variables --- */
Declarations : Declaration Declarations
             | /* vide */
             ;

Declaration : ListeIdentifiants DEUX_POINTS Type POINT_VIRGULE
            ;

ListeIdentifiants : IDENTIFIANT VIRGULE ListeIdentifiants
                  | IDENTIFIANT
                  ;

/* --- Instructions --- */

Instructions : Instruction Instructions
             | /* vide */
             ;

Instruction : IDENTIFIANT SuiteInstruction
            | LireInst
            | EcrireInst
            | RetournerInst
            ;

SuiteInstruction : AFFECTATION Expression POINT_VIRGULE
                 | PAREN_OUVRANTE Arguments PAREN_FERMANTE POINT_VIRGULE
                 ;

LireInst : LIRE PAREN_OUVRANTE IDENTIFIANT PAREN_FERMANTE POINT_VIRGULE
         ;

EcrireInst : ECRIRE PAREN_OUVRANTE Expression PAREN_FERMANTE POINT_VIRGULE
           | ECRIRE PAREN_OUVRANTE CHAINE PAREN_FERMANTE POINT_VIRGULE
           ;
RetournerInst : RETOURNER Expression POINT_VIRGULE
              ;

/* --- Arguments et expressions --- */

Arguments : ListeArgs
          | /* vide */
          ;

ListeArgs : Expression VIRGULE ListeArgs
          | Expression
          ;

Expression : Expression PLUS Terme
           | Expression MOINS Terme
           | Terme
           ;

Terme : Terme MULT Facteur
      | Terme DIV Facteur
      | Facteur
      ;

Facteur : PAREN_OUVRANTE Expression PAREN_FERMANTE
        | AppelFonction
        | IDENTIFIANT
        | ENTIER
        | REEL
        ;

AppelFonction : IDENTIFIANT PAREN_OUVRANTE Arguments PAREN_FERMANTE
              ;

%%

void yyerror(const char *s) {
    fprintf(stderr, "Ligne %d : Erreur syntaxique : %s\n", nb_lignes, s);
}

int main(int argc, char **argv) {
    if (argc > 1) {
        yyin = fopen(argv[1], "r");
        if (!yyin) {
            fprintf(stderr, "Erreur : impossible d'ouvrir %s\n", argv[1]);
            return 1;
        }
    }

    int resultat = yyparse();

    if (argc > 1) fclose(yyin);

    if (resultat == 0 && nb_erreurs == 0) {
        printf("Analyse lexicale : OK\n");
        printf("Analyse syntaxique : OK\n");
        return 0;
    } else {
        if (nb_erreurs > 0) {
            printf("Analyse lexicale : ECHEC (%d erreur(s))\n", nb_erreurs);
        } else {
            printf("Analyse lexicale : OK\n");
        }
        printf("Analyse syntaxique : ECHEC\n");
        return 1;
    }
}