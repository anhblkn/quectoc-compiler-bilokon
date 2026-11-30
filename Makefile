# QuectoC Part I -- lexical analyzer
CC      ?= gcc
CFLAGS  ?= -Wall -Wextra -O1
BUILD   := build

all: $(BUILD)/quectoc-scanner

$(BUILD)/lex.yy.c: scanner.l | $(BUILD)
	flex -o $@ scanner.l

$(BUILD)/quectoc-scanner: $(BUILD)/lex.yy.c
	$(CC) $(CFLAGS) -o $@ $<

$(BUILD):
	mkdir -p $(BUILD)

test: all
	./tests/run_tests.sh

clean:
	rm -rf $(BUILD) tests/observed

.PHONY: all test clean
