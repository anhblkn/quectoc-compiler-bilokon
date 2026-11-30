/*
 * scanner.l -- QuectoC lexical analyzer (CSC 4343, Individual Project, Part I)
 *
 * Standalone Flex scanner. Reads standard input, writes one record per token
 * to stdout, one record per lexical error to stderr, and a single summary
 * line to stdout at EOF.  Exit status: 0 if no lexical errors, otherwise 1.
 *
 *   token record : line:column  TOKEN_NAME  original_lexeme     (stdout)
 *   error record : line:column  LEX_ERROR  reason               (stderr)
 *   summary      : SCAN_OK|SCAN_ERROR  tokens=N  errors=E       (stdout)
 *
 * Positions: line and column both start at 1.  Every source byte advances the
 * column by one (TAB and CR included); LF moves to column 1 of the next line,
 * so CRLF advances the line once.  Skipped text updates positions too.
 */
%{
#include <stdio.h>

/* ---- source position bookkeeping ------------------------------------- */
static int cur_line = 1, cur_col = 1;   /* position of the next unread byte */
static int tok_line = 1, tok_col = 1;   /* start position of current match  */
static int cmt_line = 0, cmt_col = 0;   /* saved opener of a block comment  */
static int str_line = 0, str_col = 0;   /* saved opener of a quoted string  */

static int n_tokens = 0;                /* N: successful tokens             */
static int n_errors = 0;                /* E: lexical errors                */

/* Runs before every rule action: remember where the match starts, then
 * advance the running position over all bytes of the match.             */
#define YY_USER_ACTION                                              \
    tok_line = cur_line; tok_col = cur_col;                         \
    for (int i_ = 0; i_ < yyleng; i_++) {                           \
        if (yytext[i_] == '\n') { cur_line++; cur_col = 1; }        \
        else                    { cur_col++; }                      \
    }

static void emit(const char *name)
{
    printf("%d:%d  %s  %s\n", tok_line, tok_col, name, yytext);
    n_tokens++;
}

static void lex_error(int line, int col, const char *reason)
{
    fprintf(stderr, "%d:%d  LEX_ERROR  %s\n", line, col, reason);
    n_errors++;
}
%}

%option noyywrap nounput noinput

/* Exclusive scanning modes: inside them no INITIAL rule can fire. */
%x COMMENT
%x STR

LETTER      [A-Za-z_]
DIGIT       [0-9]
HEXDIGIT    [0-9A-Fa-f]

%%

    /* ---------- keywords (before IDENTIFIER: wins ties on length) ------ */
"let"       { emit("KW_LET");   }
"print"     { emit("KW_PRINT"); }
"int"       { emit("KW_INT");   }
"if"        { emit("KW_IF");    }
"else"      { emit("KW_ELSE");  }
"for"       { emit("KW_FOR");   }
"while"     { emit("KW_WHILE"); }

    /* ---------- identifiers -------------------------------------------- */
{LETTER}({LETTER}|{DIGIT})*   { emit("IDENTIFIER"); }

    /* ---------- integers: valid forms listed BEFORE the malformed rule -- */
0[xX]{HEXDIGIT}+              { emit("INT_LITERAL"); }
{DIGIT}+                      { emit("INT_LITERAL"); }

    /* A numeric candidate starts with a digit, or a dot followed by a digit,
     * and runs while letters, digits, underscores or dots follow.  It is
     * longer than the valid rules whenever the spelling is not a valid
     * integer, so it only fires for malformed numbers.                     */
({DIGIT}|"."{DIGIT})[A-Za-z0-9_.]*  { lex_error(tok_line, tok_col, "invalid integer spelling"); }

    /* ---------- operators (two-character forms win by longest match) --- */
"=="        { emit("EQ");      }
"!="        { emit("NE");      }
"<="        { emit("LE");      }
">="        { emit("GE");      }
"="         { emit("ASSIGN");  }
"<"         { emit("LT");      }
">"         { emit("GT");      }
"+"         { emit("PLUS");    }
"-"         { emit("MINUS");   }
"*"         { emit("STAR");    }
"/"         { emit("SLASH");   }
"%"         { emit("PERCENT"); }

    /* ---------- delimiters --------------------------------------------- */
";"         { emit("SEMICOLON"); }
"("         { emit("LPAREN");    }
")"         { emit("RPAREN");    }
"{"         { emit("LBRACE");    }
"}"         { emit("RBRACE");    }

    /* ---------- skipped text ------------------------------------------- */
[ \t\r\n]+          { /* white space */ }
"//"[^\n]*          { /* line comment: up to, not including, the LF */ }

"/*"                { cmt_line = tok_line; cmt_col = tok_col; BEGIN(COMMENT); }

<COMMENT>"*/"       { BEGIN(INITIAL); }
<COMMENT>[^*\n]+    { /* comment body */ }
<COMMENT>"*"        { /* lone star inside comment */ }
<COMMENT>\n         { /* newline inside comment */ }
<COMMENT><<EOF>>    { lex_error(cmt_line, cmt_col, "unterminated block comment");
                      BEGIN(INITIAL); return 0; }

    /* ---------- quoted text -------------------------------------------- */
\"                  { str_line = tok_line; str_col = tok_col;
                      emit("STRING_BEGIN"); BEGIN(STR); }

<STR>\"             { emit("STRING_END"); BEGIN(INITIAL); }
<STR>[^"\r\n]+      { emit("STRING_TEXT"); }
<STR>\r\n|\r|\n     { lex_error(str_line, str_col, "unterminated string");
                      BEGIN(INITIAL); }
<STR><<EOF>>        { lex_error(str_line, str_col, "unterminated string");
                      BEGIN(INITIAL); return 0; }

    /* ---------- anything else: one error per character ----------------- */
.                   { lex_error(tok_line, tok_col, "unexpected character"); }

<<EOF>>             { return 0; }

%%

int main(void)
{
    yylex();
    printf("%s  tokens=%d  errors=%d\n",
           n_errors == 0 ? "SCAN_OK" : "SCAN_ERROR", n_tokens, n_errors);
    return n_errors == 0 ? 0 : 1;
}
