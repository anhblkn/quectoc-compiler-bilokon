/*
 * main.c -- driver and diagnostics for quectoc-parser (Part II)
 *
 *   accepted      : stdout "PARSE_OK",   stderr empty,                      exit 0
 *   syntax error : stdout "PARSE_ERROR", stderr "PARSER_ERROR L:C syntax error", exit 1
 *   lexical error: stdout "PARSE_ERROR", stderr "LEX_ERROR L:C reason",      exit 1
 *
 * Exactly one diagnostic is produced; the program stops at the first error.
 */
#include <stdio.h>
#include <stdlib.h>

int yyparse(void);

/* start position of the most recent token returned by yylex (the lookahead);
 * at EOF it is the next source position.  Maintained by scanner.l.        */
extern int tok_line, tok_col;

/* called by Bison on a syntax error; msg is ignored, text is fixed by spec */
void yyerror(const char *msg)
{
    (void)msg;
    printf("PARSE_ERROR\n");
    fprintf(stderr, "PARSER_ERROR %d:%d syntax error\n", tok_line, tok_col);
}

/* called by the scanner; ends the run so no parser diagnostic can follow */
void lex_fail(int line, int col, const char *reason)
{
    printf("PARSE_ERROR\n");
    fprintf(stderr, "LEX_ERROR %d:%d %s\n", line, col, reason);
    exit(1);
}

int main(void)
{
    if (yyparse() == 0) {
        printf("PARSE_OK\n");
        return 0;
    }
    return 1;
}
