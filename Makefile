# Tools
LEX = flex
YACC = bison
CC = gcc


# Compiler flags
CFLAGS = -Wall

all: lexer compilateur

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
.PHONY: all clean lexer compilateur
