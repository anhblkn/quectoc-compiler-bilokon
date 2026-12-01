# QuectoC Part II -- Flex/Bison syntax recognizer
CC      ?= gcc
CFLAGS  ?= -Wall -Wextra -O1
BUILD   := build

all: $(BUILD)/quectoc-parser

$(BUILD)/parser.tab.c $(BUILD)/parser.tab.h: parser.y | $(BUILD)
	bison -Wall -d -o $(BUILD)/parser.tab.c parser.y

$(BUILD)/lex.yy.c: scanner.l $(BUILD)/parser.tab.h
	flex -o $@ scanner.l

$(BUILD)/quectoc-parser: $(BUILD)/parser.tab.c $(BUILD)/lex.yy.c main.c
	$(CC) $(CFLAGS) -I$(BUILD) -o $@ $(BUILD)/parser.tab.c $(BUILD)/lex.yy.c main.c

$(BUILD):
	mkdir -p $(BUILD)

test: all
	./tests/run_tests.sh

clean:
	rm -rf $(BUILD) tests/observed

.PHONY: all test clean
