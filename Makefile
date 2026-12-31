# Tools
LEX = flex
YACC = bison
CC = gcc


# Compiler flags
CFLAGS = -Wall

all: lexer compilateur

test: compilateur lexer
	@set -e; \
	for f in tests/valides/projet4.algo tests/valides/reels.algo tests/valides/tokens_simples.algo tests/valides/valide_chaine.algo; do \
		echo "LEXER $$f"; \
		./lexer "$$f" >/tmp/mini-compiler-lexer.out || { cat /tmp/mini-compiler-lexer.out; exit 1; }; \
	done; \
	for f in tests/invalides/caractere_interdit.algo tests/invalides/operateur_incomplet.algo tests/invalides/lex_chaine_non_fermee.algo; do \
		echo "LEXER $$f"; \
		if ./lexer "$$f" >/tmp/mini-compiler-lexer-invalid.out 2>&1; then \
			echo "ERREUR: test lexical invalide accepte : $$f"; cat /tmp/mini-compiler-lexer-invalid.out; exit 1; \
		fi; \
	done; \
	for f in tests/valides/projet4.algo tests/valides/test_minimal.algo tests/valides/syn_fonction_sans_param.algo tests/valides/syn_priorites.algo tests/valides/valide_chaine.algo; do \
		echo "TEST $${f}"; \
		./compilateur "$$f" >/tmp/mini-compiler-valid.out || { cat /tmp/mini-compiler-valid.out; exit 1; }; \
	done; \
	for f in tests/invalides/*.algo; do \
		echo "TEST $${f}"; \
		if ./compilateur "$$f" >/tmp/mini-compiler-invalid.out 2>&1; then \
			echo "ERREUR: test invalide accepte : $$f"; cat /tmp/mini-compiler-invalid.out; exit 1; \
		fi; \
	done

# Generate the parser and lexer executables
compilateur: parser.tab.c lex.yy.c
	$(CC) $(CFLAGS) parser.tab.c lex.yy.c -o compilateur

lexer: lex.yy.c parser.tab.h
	$(CC) $(CFLAGS) -DLEXER_STANDALONE lex.yy.c -o lexer

# Generate the parser source from the Bison file
parser.tab.c parser.tab.h: src/parser.y
	$(YACC) -d src/parser.y

# Generate C source from the Flex file
lex.yy.c: src/lexer.l parser.tab.h
	$(LEX) -o lex.yy.c src/lexer.l

	
# Remove generated files
clean:
	rm -f parser.tab.c parser.tab.h lex.yy.c lexer compilateur

# Targets that are not actual files
.PHONY: all test clean lexer compilateur
