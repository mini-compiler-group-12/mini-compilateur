%{
#include <stdio.h>

int nb_lignes  = 1;
int nb_erreurs = 0;
%}

%option noyywrap

%%

"Algorithme"    { printf("Ligne %d : ALGORITHME(%s)\n", nb_lignes, yytext); }
"Variables"     { printf("Ligne %d : VARIABLES(%s)\n", nb_lignes, yytext); }
"Debut"         { printf("Ligne %d : DEBUT(%s)\n", nb_lignes, yytext); }
"Fin"           { printf("Ligne %d : FIN(%s)\n", nb_lignes, yytext); }
"Fonction"      { printf("Ligne %d : FONCTION(%s)\n", nb_lignes, yytext); }
"FinFonction"   { printf("Ligne %d : FIN_FONCTION(%s)\n", nb_lignes, yytext); }
"Procedure"     { printf("Ligne %d : PROCEDURE(%s)\n", nb_lignes, yytext); }
"FinProcedure"  { printf("Ligne %d : FIN_PROCEDURE(%s)\n", nb_lignes, yytext); }
"Retourner"     { printf("Ligne %d : RETOURNER(%s)\n", nb_lignes, yytext); }
"Entier"        { printf("Ligne %d : TYPE_ENTIER(%s)\n", nb_lignes, yytext); }
"Reel"          { printf("Ligne %d : TYPE_REEL(%s)\n", nb_lignes, yytext); }
"Lire"          { printf("Ligne %d : LIRE(%s)\n", nb_lignes, yytext); }
"Ecrire"        { printf("Ligne %d : ECRIRE(%s)\n", nb_lignes, yytext); }

[a-zA-Z][a-zA-Z0-9_]*   { printf("Ligne %d : IDENTIFIANT(%s)\n", nb_lignes, yytext); }

[0-9]+\.[0-9]+   { printf("Ligne %d : REEL(%s)\n", nb_lignes, yytext); }
[0-9]+           { printf("Ligne %d : ENTIER(%s)\n", nb_lignes, yytext); }

"<-"    { printf("Ligne %d : AFFECTATION(%s)\n", nb_lignes, yytext); }
"+"     { printf("Ligne %d : PLUS(%s)\n", nb_lignes, yytext); }
"-"     { printf("Ligne %d : MOINS(%s)\n", nb_lignes, yytext); }
"*"     { printf("Ligne %d : MULT(%s)\n", nb_lignes, yytext); }
"/"     { printf("Ligne %d : DIV(%s)\n", nb_lignes, yytext); }

"("     { printf("Ligne %d : PAREN_OUVRANTE(%s)\n", nb_lignes, yytext); }
")"     { printf("Ligne %d : PAREN_FERMANTE(%s)\n", nb_lignes, yytext); }
","     { printf("Ligne %d : VIRGULE(%s)\n", nb_lignes, yytext); }
";"     { printf("Ligne %d : POINT_VIRGULE(%s)\n", nb_lignes, yytext); }
":"     { printf("Ligne %d : DEUX_POINTS(%s)\n", nb_lignes, yytext); }

\"[^"\n]*\"    { printf("Ligne %d : CHAINE(%s)\n", nb_lignes, yytext); }
\"[^"\n]*      { printf("Ligne %d : ERREUR LEXICALE : chaine non fermee %s\n", nb_lignes, yytext); nb_erreurs++; }

\'[^'\n]*\'    { printf("Ligne %d : CHAINE(%s)\n", nb_lignes, yytext); }
\'[^'\n]*      { printf("Ligne %d : ERREUR LEXICALE : chaine non fermee %s\n", nb_lignes, yytext); nb_erreurs++; }


[ \t\r]+   { /* espaces, tabulations, CR : ignores */ }
\n         { nb_lignes++; }

.   {
        printf("Ligne %d : ERREUR LEXICALE : caractere interdit '%s'\n",
               nb_lignes, yytext);
        nb_erreurs++;
    }

%%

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
