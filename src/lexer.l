%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "parser.tab.h"

int nb_lignes  = 1;
int nb_erreurs = 0;

#ifdef LEXER_STANDALONE
#define EMETTRE_TOKEN(nom) \
    printf("Ligne %d : %s(%s)\n", nb_lignes, #nom, yytext)
#else
#define EMETTRE_TOKEN(nom) return nom
#endif
%}

%option noyywrap
%option nounput
%option noinput

%%

"Algorithme"    { EMETTRE_TOKEN(ALGORITHME); }
"Variables"     { EMETTRE_TOKEN(VARIABLES); }
"Debut"         { EMETTRE_TOKEN(DEBUT); }
"Fin"           { EMETTRE_TOKEN(FIN); }
"Fonction"      { EMETTRE_TOKEN(FONCTION); }
"FinFonction"   { EMETTRE_TOKEN(FIN_FONCTION); }
"Procedure"     { EMETTRE_TOKEN(PROCEDURE); }
"FinProcedure"  { EMETTRE_TOKEN(FIN_PROCEDURE); }
"Retourner"     { EMETTRE_TOKEN(RETOURNER); }
"Entier"        { EMETTRE_TOKEN(TYPE_ENTIER); }
"Reel"          { EMETTRE_TOKEN(TYPE_REEL); }
"Lire"          { EMETTRE_TOKEN(LIRE); }
"Ecrire"        { EMETTRE_TOKEN(ECRIRE); }
\"[^"]*\"   {
#ifdef LEXER_STANDALONE
                EMETTRE_TOKEN(CHAINE);
#else
                yylval.chaine = strdup(yytext);
                return CHAINE;
#endif
            }

[a-zA-Z][a-zA-Z0-9_]*   {
#ifdef LEXER_STANDALONE
                            EMETTRE_TOKEN(IDENTIFIANT);
#else
                            yylval.chaine = strdup(yytext);
                            return IDENTIFIANT;
#endif
                        }

[0-9]+\.[0-9]+   {
#ifdef LEXER_STANDALONE
                            EMETTRE_TOKEN(REEL);
#else
                            yylval.reel = atof(yytext);
                            return REEL;
#endif
                        }
[0-9]+           {
#ifdef LEXER_STANDALONE
                            EMETTRE_TOKEN(ENTIER);
#else
                            yylval.entier = atoi(yytext);
                            return ENTIER;
#endif
                        }

"<-"    { EMETTRE_TOKEN(AFFECTATION); }
"+"     { EMETTRE_TOKEN(PLUS); }
"-"     { EMETTRE_TOKEN(MOINS); }
"*"     { EMETTRE_TOKEN(MULT); }
"/"     { EMETTRE_TOKEN(DIV); }

"("     { EMETTRE_TOKEN(PAREN_OUVRANTE); }
")"     { EMETTRE_TOKEN(PAREN_FERMANTE); }
","     { EMETTRE_TOKEN(VIRGULE); }
";"     { EMETTRE_TOKEN(POINT_VIRGULE); }
":"     { EMETTRE_TOKEN(DEUX_POINTS); }

[ \t\r]+   { /* ignorer espaces */ }
\n         { nb_lignes++; }
\"[^"]*   {  /*les chaines non fermées*/
              printf("Ligne %d : ERREUR LEXICALE : chaine non fermee\n", nb_lignes);
              nb_erreurs++;
          }


.   {
        printf("Ligne %d : ERREUR LEXICALE : caractere interdit '%s'\n",
               nb_lignes, yytext);
        nb_erreurs++;
    }

%%

#ifdef LEXER_STANDALONE
int main(int argc, char **argv)
{
    if (argc > 1) {
        if (!(yyin = fopen(argv[1], "r"))) {
            fprintf(stderr, "Erreur : impossible d'ouvrir %s\n", argv[1]);
            return 1;
        }
    }

    yylex();

    if (argc > 1)
        fclose(yyin);

    return nb_erreurs;
}
#endif