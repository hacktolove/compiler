CC      = gcc
CFLAGS  = -Wall
TARGET  = analyzer

# Linux's flex runtime needs -lfl for yywrap(); macOS's linker doesn't have
# that library at all. Since analyzer.l uses "%option noyywrap", -lfl isn't
# actually required on either platform, so we don't link it.

all: $(TARGET)

$(TARGET): lex.yy.c
	$(CC) $(CFLAGS) lex.yy.c -o $(TARGET)

lex.yy.c: analyzer.l
	flex -o lex.yy.c analyzer.l

run: $(TARGET)
	./$(TARGET) sample_input.txt

clean:
	rm -f lex.yy.c $(TARGET) *.o

.PHONY: all run clean
