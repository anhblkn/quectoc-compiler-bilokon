# QuectoC – Part II: Syntax analysis (Flex + Bison)

`build/quectoc-parser` reads a QuectoC program from standard input and decides
whether it is syntactically valid. Syntax recognition only: no AST, evaluation
or semantic checks.

| Outcome | stdout | stderr | status |
|---------|--------|--------|--------|
| accepted | `PARSE_OK` | empty | 0 |
| syntax error | `PARSE_ERROR` | `PARSER_ERROR L:C syntax error` | 1 |
| lexical error | `PARSE_ERROR` | `LEX_ERROR L:C reason` | 1 |

Reasons: `unexpected character`, `invalid integer spelling`,
`unterminated block comment`, `unterminated string`.
Exactly one diagnostic is printed and the run stops at the first error.
Positions start at 1:1; each byte (TAB, CR included) adds one column; LF starts
a new line, so CRLF advances the line once. A syntax error is reported at the
start of the lookahead token (at EOF: the next position).

## Files
```
parser.y     Bison grammar (conflict free, %expect 0); declares all tokens
scanner.l    Flex scanner; includes parser.tab.h and returns token names
main.c       driver, yyerror (syntax diagnostics), lex_fail (lexical diagnostics)
Makefile     make / make test / make clean
tests/       inputs/ (39 .qc files), expected/, observed/, run_tests.sh
ref/reference_parser.py   independent reference model used to derive tests/expected
```

## Build and test
Requires `flex`, `bison` (3.8+), `gcc`, `make`, `bash`.
```bash
make          # bison -Wall -d -o build/parser.tab.c parser.y ; flex ... ; cc ...
printf 'let a = 1;\nprint(a + 2);\n' | ./build/quectoc-parser     # PARSE_OK
make test     # runs every tests/inputs/*.qc and prints PASS/FAIL (run after every change)
```
