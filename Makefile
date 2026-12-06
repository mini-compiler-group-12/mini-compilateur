# Tools
LEX = flex
CC = gcc

# Compiler flags
CFLAGS = -Wall

# Generate the lexer executable
lexer: lex.yy.c
	$(CC) $(CFLAGS) lex.yy.c -o lexer

# Generate C source from the Flex file
lex.yy.c: src/lexer.l
	$(LEX) -o lex.yy.c src/lexer.l

# Run tests with valid input
test: lexer
	./lexer < tests/valides/projet4.algo

# Remove generated files
clean:
	rm -f lex.yy.c lexer

# Targets that are not actual files
.PHONY: test clean