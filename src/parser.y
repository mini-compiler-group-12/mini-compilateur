%code requires {
#ifndef SEMANTIC_TYPES_DEFINED
#define SEMANTIC_TYPES_DEFINED
typedef struct NameList {
    char *name;
    struct NameList *next;
} NameList;

typedef struct ExprInfo {
    int type;
} ExprInfo;

typedef struct ArgInfo {
    int count;
    int types[64];
} ArgInfo;

typedef struct SuiteInfo {
    int kind;
    ExprInfo expr;
    ArgInfo args;
} SuiteInfo;
#endif
}

%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern int nb_lignes;
extern int nb_erreurs;
extern FILE *yyin;
extern int yylex(void);

void yyerror(const char *s);

enum { TYPE_INCONNU = 0, TYPE_ENTIER_VAL = 1, TYPE_REEL_VAL = 2 };

#ifndef SEMANTIC_TYPES_DEFINED
#define SEMANTIC_TYPES_DEFINED
typedef struct NameList {
    char *name;
    struct NameList *next;
} NameList;

typedef struct ExprInfo {
    int type;
} ExprInfo;

typedef struct ArgInfo {
    int count;
    int types[64];
} ArgInfo;

typedef struct SuiteInfo {
    int kind;
    ExprInfo expr;
    ArgInfo args;
} SuiteInfo;
#endif

typedef struct Symbol {
    char *name;
    int kind; /* 1 variable, 2 parametre, 3 fonction, 4 procedure */
    int type;
    int param_count;
    int param_types[64];
    struct Symbol *next;
} Symbol;

typedef struct Scope {
    Symbol *symbols;
    struct Scope *next;
} Scope;

static Scope *scope_stack = NULL;
static Symbol *current_subprogram = NULL;
static int nb_erreurs_semantiques = 0;

static void erreur_semantique(const char *message) {
    fprintf(stderr, "Ligne %d : Erreur semantique : %s\n", nb_lignes, message);
    nb_erreurs_semantiques++;
}

static void push_scope(void) {
    Scope *scope = (Scope *)calloc(1, sizeof(Scope));
    scope->next = scope_stack;
    scope_stack = scope;
}

static void pop_scope(void) {
    Scope *scope = scope_stack;
    Symbol *symbol;
    if (!scope) return;
    scope_stack = scope->next;
    for (symbol = scope->symbols; symbol; ) {
        Symbol *suivant = symbol->next;
        free(symbol->name);
        free(symbol);
        symbol = suivant;
    }
    free(scope);
}

static Symbol *chercher_symbole(const char *name) {
    Scope *scope;
    for (scope = scope_stack; scope; scope = scope->next) {
        Symbol *symbol;
        for (symbol = scope->symbols; symbol; symbol = symbol->next) {
            if (strcmp(symbol->name, name) == 0) return symbol;
        }
    }
    return NULL;
}

static Symbol *ajouter_symbole(const char *name, int kind, int type) {
    Symbol *ancien;
    if (!scope_stack) push_scope();
    for (ancien = scope_stack->symbols; ancien; ancien = ancien->next) {
        if (strcmp(ancien->name, name) == 0) {
            char message[256];
            snprintf(message, sizeof(message), "identifiant '%s' deja declare", name);
            erreur_semantique(message);
            return ancien;
        }
    }
    {
        Symbol *symbol = (Symbol *)calloc(1, sizeof(Symbol));
        symbol->name = strdup(name);
        symbol->kind = kind;
        symbol->type = type;
        symbol->next = scope_stack->symbols;
        scope_stack->symbols = symbol;
        return symbol;
    }
}

static int type_binaire(int gauche, int droite) {
    if (gauche == TYPE_INCONNU || droite == TYPE_INCONNU)
        return TYPE_INCONNU;
    if (gauche == TYPE_REEL_VAL || droite == TYPE_REEL_VAL)
        return TYPE_REEL_VAL;
    return TYPE_ENTIER_VAL;
}

static void enter_subprogram(const char *name, int kind) {
    Symbol *symbol = ajouter_symbole(name, kind, TYPE_INCONNU);
    current_subprogram = symbol;
    push_scope();
}

static void set_return_type(int type) {
    if (current_subprogram) current_subprogram->type = type;
}

static void add_param(const char *name, int type) {
    Symbol *symbol = ajouter_symbole(name, 2, type);
    if (current_subprogram && symbol &&
        current_subprogram->param_count < 64) {
        current_subprogram->param_types[current_subprogram->param_count++] = type;
    }
}

static void leave_subprogram(void) {
    pop_scope();
    current_subprogram = NULL;
}

static void check_call(const char *name, const ArgInfo *args, int expression) {
    Symbol *symbol = chercher_symbole(name);
    char message[256];
    if (!symbol) {
        snprintf(message, sizeof(message), "appel de '%s' non declare", name);
        erreur_semantique(message);
        return;
    }
    if (expression) {
        if (symbol->kind != 3) {
            snprintf(message, sizeof(message), "'%s' n'est pas une fonction", name);
            erreur_semantique(message);
        }
    } else if (symbol->kind != 4) {
        snprintf(message, sizeof(message), "'%s' n'est pas une procedure", name);
        erreur_semantique(message);
    }
    if ((symbol->kind == 3 || symbol->kind == 4) &&
        symbol->param_count != args->count) {
        snprintf(message, sizeof(message),
                 "appel de '%s' avec %d argument(s), attendu %d",
                 name, args->count, symbol->param_count);
        erreur_semantique(message);
    } else if (symbol->kind == 3 || symbol->kind == 4) {
        int i;
        for (i = 0; i < args->count && i < symbol->param_count; i++) {
            if (args->types[i] == TYPE_REEL_VAL &&
                symbol->param_types[i] == TYPE_ENTIER_VAL) {
                snprintf(message, sizeof(message),
                         "argument %d de '%s' incompatible : Reel attendu Entier",
                         i + 1, name);
                erreur_semantique(message);
            }
        }
    }
}
%}

%union {
    char *chaine;
    int entier;
    double reel;
    NameList *names;
    ExprInfo expr;
    ArgInfo args;
    SuiteInfo suite;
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

%type <names> ListeIdentifiants
%type <entier> Type
%type <expr> Expression Terme Facteur AppelFonction
%type <args> Arguments ListeArgs
%type <suite> SuiteInstruction

%left PLUS MOINS
%left MULT DIV

%start Programme

%%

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

SousProgramme : Fonction
              | Procedure
              ;

Fonction : FONCTION IDENTIFIANT
           {
               enter_subprogram($2, 3);
               free($2);
           }
           PAREN_OUVRANTE Params PAREN_FERMANTE DEUX_POINTS Type
           {
               set_return_type($8);
           }
           DEBUT Instructions FIN_FONCTION
           {
               leave_subprogram();
           }
         ;

Procedure : PROCEDURE IDENTIFIANT
            {
                enter_subprogram($2, 4);
                free($2);
            }
            PAREN_OUVRANTE Params PAREN_FERMANTE DEBUT Instructions FIN_PROCEDURE
            {
                leave_subprogram();
            }
          ;

Params : ListeParams
       | /* vide */
       ;

ListeParams : Param VIRGULE ListeParams
            | Param
            ;

Param : IDENTIFIANT DEUX_POINTS Type
      {
          add_param($1, $3);
          free($1);
      }
      ;

Type : TYPE_ENTIER { $$ = TYPE_ENTIER_VAL; }
     | TYPE_REEL   { $$ = TYPE_REEL_VAL; }
     ;

Declarations : Declaration Declarations
             | /* vide */
             ;

Declaration : ListeIdentifiants DEUX_POINTS Type POINT_VIRGULE
            {
                NameList *names = $1;
                while (names) {
                    NameList *next = names->next;
                    ajouter_symbole(names->name, 1, $3);
                    free(names->name);
                    free(names);
                    names = next;
                }
            }
            ;

ListeIdentifiants : IDENTIFIANT VIRGULE ListeIdentifiants
                  {
                      NameList *list = (NameList *)calloc(1, sizeof(NameList));
                      list->name = $1;
                      list->next = $3;
                      $$ = list;
                  }
                  | IDENTIFIANT
                  {
                      NameList *list = (NameList *)calloc(1, sizeof(NameList));
                      list->name = $1;
                      list->next = NULL;
                      $$ = list;
                  }
                  ;

Instructions : Instruction Instructions
             | /* vide */
             ;

Instruction : IDENTIFIANT SuiteInstruction
            {
                if ($2.kind == 1) {
                    Symbol *variable = chercher_symbole($1);
                    if (!variable) {
                        char message[256];
                        snprintf(message, sizeof(message),
                                 "variable '%s' non declaree", $1);
                        erreur_semantique(message);
                    } else if (variable->kind != 1 && variable->kind != 2) {
                        char message[256];
                        snprintf(message, sizeof(message),
                                 "'%s' ne peut pas recevoir une affectation", $1);
                        erreur_semantique(message);
                    } else if ($2.expr.type == TYPE_REEL_VAL &&
                               variable->type == TYPE_ENTIER_VAL) {
                        char message[256];
                        snprintf(message, sizeof(message),
                                 "affectation incompatible : Reel vers Entier pour '%s'", $1);
                        erreur_semantique(message);
                    }
                } else {
                    check_call($1, &$2.args, 0);
                }
                free($1);
            }
            | LireInst
            | EcrireInst
            | RetournerInst
            ;

SuiteInstruction : AFFECTATION Expression POINT_VIRGULE
                 {
                     $$.kind = 1;
                     $$.expr = $2;
                 }
                 | PAREN_OUVRANTE Arguments PAREN_FERMANTE POINT_VIRGULE
                 {
                     $$.kind = 2;
                     $$.args = $2;
                 }
                 ;

LireInst : LIRE PAREN_OUVRANTE IDENTIFIANT PAREN_FERMANTE POINT_VIRGULE
         {
             Symbol *variable = chercher_symbole($3);
             if (!variable) {
                 char message[256];
                 snprintf(message, sizeof(message),
                          "variable '%s' utilisee par Lire non declaree", $3);
                 erreur_semantique(message);
             } else if (variable->kind != 1 && variable->kind != 2) {
                 char message[256];
                 snprintf(message, sizeof(message),
                          "'%s' ne peut pas etre utilisee par Lire", $3);
                 erreur_semantique(message);
             }
             free($3);
         }
         ;

EcrireInst : ECRIRE PAREN_OUVRANTE Expression PAREN_FERMANTE POINT_VIRGULE
           | ECRIRE PAREN_OUVRANTE CHAINE PAREN_FERMANTE POINT_VIRGULE
           {
               free($3);
           }
           ;

RetournerInst : RETOURNER Expression POINT_VIRGULE
              {
                  if (!current_subprogram) {
                      erreur_semantique("Retourner utilise hors d'un sous-programme");
                  } else if (current_subprogram->kind == 4) {
                      erreur_semantique("Retourner interdit dans une procedure");
                  } else if ($2.type == TYPE_REEL_VAL &&
                             current_subprogram->type == TYPE_ENTIER_VAL) {
                      erreur_semantique("type retourne Reel incompatible avec une fonction Entier");
                  }
              }
              ;

Arguments : ListeArgs { $$ = $1; }
          | /* vide */
          {
              $$.count = 0;
              memset($$.types, 0, sizeof($$.types));
          }
          ;

ListeArgs : Expression VIRGULE ListeArgs
          {
              int i;
              $$.count = $3.count + 1;
              $$.types[0] = $1.type;
              for (i = 0; i < $3.count && i + 1 < 64; i++)
                  $$.types[i + 1] = $3.types[i];
          }
          | Expression
          {
              $$.count = 1;
              $$.types[0] = $1.type;
          }
          ;

Expression : Expression PLUS Terme
           { $$.type = type_binaire($1.type, $3.type); }
           | Expression MOINS Terme
           { $$.type = type_binaire($1.type, $3.type); }
           | Terme
           { $$ = $1; }
           ;

Terme : Terme MULT Facteur
      { $$.type = type_binaire($1.type, $3.type); }
      | Terme DIV Facteur
      { $$.type = type_binaire($1.type, $3.type); }
      | Facteur
      { $$ = $1; }
      ;

Facteur : PAREN_OUVRANTE Expression PAREN_FERMANTE
        { $$ = $2; }
        | AppelFonction
        { $$ = $1; }
        | IDENTIFIANT
        {
            Symbol *symbol = chercher_symbole($1);
            $$.type = symbol ? symbol->type : TYPE_INCONNU;
            if (!symbol) {
                char message[256];
                snprintf(message, sizeof(message),
                         "identifiant '%s' non declare", $1);
                erreur_semantique(message);
            } else if (symbol->kind == 3 || symbol->kind == 4) {
                char message[256];
                snprintf(message, sizeof(message),
                         "appel obligatoire pour '%s'", $1);
                erreur_semantique(message);
            }
            free($1);
        }
        | ENTIER
        { $$.type = TYPE_ENTIER_VAL; }
        | REEL
        { $$.type = TYPE_REEL_VAL; }
        ;

AppelFonction : IDENTIFIANT PAREN_OUVRANTE Arguments PAREN_FERMANTE
              {
                  check_call($1, &$3, 1);
                  {
                      Symbol *symbol = chercher_symbole($1);
                      $$.type = symbol ? symbol->type : TYPE_INCONNU;
                  }
                  free($1);
              }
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

    push_scope();
    int resultat = yyparse();

    pop_scope();
    if (argc > 1) fclose(yyin);

    if (nb_erreurs > 0) {
        printf("Analyse lexicale : ECHEC (%d erreur(s))\n", nb_erreurs);
    } else {
        printf("Analyse lexicale : OK\n");
    }
    if (resultat != 0) {
        printf("Analyse syntaxique : ECHEC\n");
    } else {
        printf("Analyse syntaxique : OK\n");
    }
    if (nb_erreurs_semantiques > 0) {
        printf("Analyse semantique : ECHEC (%d erreur(s))\n",
               nb_erreurs_semantiques);
    } else if (resultat == 0 && nb_erreurs == 0) {
        printf("Analyse semantique : OK\n");
    }

    if (resultat == 0 && nb_erreurs == 0 && nb_erreurs_semantiques == 0)
        return 0;
    return 1;
}
