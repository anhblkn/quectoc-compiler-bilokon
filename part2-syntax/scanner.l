/*
 * scanner.l -- QuectoC scanner for the Part II parser.
 * Same lexical rules as Part I, but tokens are RETURNED to Bison
 * (codes from parser.tab.h) instead of printed; the first lexical
 * error ends the run.  Positions start at 1:1; every byte (TAB and
 * CR included) adds one column; LF starts a new line.
 */
%{
#include <stdio.h>
#include "parser.tab.h"

void lex_fail(int line, int col, const char *reason); /* main.c */

/* start of the token just returned (the parser's lookahead) */
int tok_line = 1, tok_col = 1;
static int cur_line = 1, cur_col = 1;  /* next unread byte */
static int cmt_line, cmt_col;  /* saved opener of block comment */
static int str_line, str_col;  /* saved opener of quoted text */

#define YY_USER_ACTION                                      \
    tok_line = cur_line; tok_col = cur_col;                 \
    for (int i_ = 0; i_ < yyleng; i_++) {                   \
        if (yytext[i_] == '\n') { cur_line++; cur_col = 1; } \
        else                    { cur_col++; }              \
    }
%}

%option noyywrap nounput noinput
%x COMMENT
%x STR

LETTER      [A-Za-z_]
DIGIT       [0-9]
HEXDIGIT    [0-9A-Fa-f]

%%

"let"       { return KW_LET;   }
"print"     { return KW_PRINT; }
"int"       { return KW_INT;   }
"if"        { return KW_IF;    }
"else"      { return KW_ELSE;  }
"for"       { return KW_FOR;   }
"while"     { return KW_WHILE; }

{LETTER}({LETTER}|{DIGIT})*         { return IDENTIFIER; }

0[xX]{HEXDIGIT}+                    { return INT_LITERAL; }
{DIGIT}+                            { return INT_LITERAL; }
({DIGIT}|"."{DIGIT})[A-Za-z0-9_.]*  {
    lex_fail(tok_line, tok_col, "invalid integer spelling"); }

"=="  { return EQ;        }
"!="  { return NE;        }
"<="  { return LE;        }
">="  { return GE;        }
"="   { return ASSIGN;    }
"<"   { return LT;        }
">"   { return GT;        }
"+"   { return PLUS;      }
"-"   { return MINUS;     }
"*"   { return STAR;      }
"/"   { return SLASH;     }
"%"   { return PERCENT;   }
";"   { return SEMICOLON; }
"("   { return LPAREN;    }
")"   { return RPAREN;    }
"{"   { return LBRACE;    }
"}"   { return RBRACE;    }

[ \t\r\n]+      { /* skip */ }
"//"[^\n]*      { /* line comment */ }
"/*"            { cmt_line = tok_line; cmt_col = tok_col;
                  BEGIN(COMMENT); }
<COMMENT>"*/"       { BEGIN(INITIAL); }
<COMMENT>[^*\n]+    { }
<COMMENT>"*"        { }
<COMMENT>\n         { }
<COMMENT><<EOF>>    {
    lex_fail(cmt_line, cmt_col, "unterminated block comment"); }

\"                  { str_line = tok_line; str_col = tok_col;
                      BEGIN(STR); return STRING_BEGIN; }
<STR>\"             { BEGIN(INITIAL); return STRING_END; }
<STR>[^"\r\n]+      { return STRING_TEXT; }
<STR>\r\n|\r|\n     {
    lex_fail(str_line, str_col, "unterminated string"); }
<STR><<EOF>>        {
    lex_fail(str_line, str_col, "unterminated string"); }

.                   {
    lex_fail(tok_line, tok_col, "unexpected character"); }

<<EOF>>             { tok_line = cur_line; tok_col = cur_col;
                      return 0; }

%%
