# QuectoC compiler (CSC 4343 individual project)

QuectoC is a very small dialect of C. This repository is built up in five parts;
this snapshot is **Part I: Lexical analysis** (tag `part1-lexical-analysis`).

## Part I – scanner

`scanner.l` builds a standalone Flex scanner, `build/quectoc-scanner`, that reads
standard input and writes

| Stream | Content |
|--------|---------|
| stdout | one record per token: `line:column  TOKEN_NAME  original_lexeme` (two spaces between fields) |
| stderr | one record per lexical error: `line:column  LEX_ERROR  reason` |
| stdout | one final summary: `SCAN_OK  tokens=N  errors=E` or `SCAN_ERROR  tokens=N  errors=E` |
| status | `0` when E = 0, otherwise `1` |

Reasons: `invalid integer spelling`, `unexpected character`,
`unterminated block comment`, `unterminated string`.

Positions start at 1:1; every byte (TAB and CR included) advances the column by
one; LF starts a new line, so CRLF advances the line once.

The summary text is not fixed by the assignment; the wording above is this
project's choice (see `scanner.l`, function `main`).

### Requirements
Linux (or GitHub Codespaces), `flex`, `gcc`, `make`, `bash`.
Optional: `python3` to re-derive expected outputs with `ref/reference_lexer.py`.

### Build, run, test
```bash
make                                   # flex -o build/lex.yy.c scanner.l ; gcc ... -o build/quectoc-scanner
echo 'let x = 0x1F;' | ./build/quectoc-scanner
make test                              # runs all tests/inputs/*.qc, prints PASS/FAIL per test
```

### Layout
```
scanner.l              the scanner (Flex source)
Makefile               build / test / clean
tests/inputs/          17 test inputs (T01..T17, *.qc)
tests/expected/        expected stdout (.out), stderr (.err), exit status (.status)
tests/observed/        results of the last `make test`
tests/run_tests.sh     regression runner (run it after every change)
ref/reference_lexer.py independent reference model used to derive tests/expected
```
