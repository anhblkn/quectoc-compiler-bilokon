/*
 * parser.y -- QuectoC syntax analyzer (CSC 4343 project, Part II)
 * Syntax recognition only: no AST, evaluation or semantic checks.
 * Token names are declared here; Bison writes them to parser.tab.h
 * and scanner.l includes that header, so both share one definition.
 */
%{
#include <stdio.h>
int  yylex(void);
void yyerror(const char *msg);      /* defined in main.c */
%}

%define parse.error simple
%expect 0                  /* grammar must be conflict free */

%token KW_LET KW_INT KW_PRINT KW_IF KW_ELSE KW_WHILE KW_FOR
%token IDENTIFIER INT_LITERAL
%token ASSIGN EQ NE LT LE GT GE
%token PLUS MINUS STAR SLASH PERCENT
%token SEMICOLON LPAREN RPAREN LBRACE RBRACE
%token STRING_BEGIN STRING_TEXT STRING_END

%start program

%%

program         : statement_list ;   /* 1+ statements, then EOF */

statement_list  : statement
                | statement_list statement
                ;

statement       : declaration
                | assignment
                | print_statement
                | if_statement
                | while_statement
                | for_statement
                | block
                ;

block           : LBRACE RBRACE            /* empty block */
                | LBRACE statement_list RBRACE
                ;

declaration     : KW_LET IDENTIFIER ASSIGN expression SEMICOLON
                | KW_INT IDENTIFIER SEMICOLON
                | KW_INT IDENTIFIER ASSIGN expression SEMICOLON
                ;

assign_core     : IDENTIFIER ASSIGN expression ;  /* no ";" */

assignment      : assign_core SEMICOLON ;

print_statement : KW_PRINT LPAREN expression  RPAREN SEMICOLON
                | KW_PRINT LPAREN quoted_text RPAREN SEMICOLON
                ;

quoted_text     : STRING_BEGIN STRING_END  /* empty text */
                | STRING_BEGIN STRING_TEXT STRING_END
                ;

if_statement    : KW_IF LPAREN condition RPAREN block
                | KW_IF LPAREN condition RPAREN block
                  KW_ELSE block
                ;

while_statement : KW_WHILE LPAREN condition RPAREN block ;

for_statement   : KW_FOR LPAREN assign_core SEMICOLON
                  condition SEMICOLON assign_core RPAREN block
                ;

condition       : expression relop expression ;  /* one comparison */

relop           : EQ | NE | LT | LE | GT | GE ;

expression      : expression PLUS  term
                | expression MINUS term
                | term
                ;

term            : term STAR    unary
                | term SLASH   unary
                | term PERCENT unary
                | unary
                ;

unary           : PLUS unary
                | MINUS unary
                | primary
                ;

primary         : INT_LITERAL
                | IDENTIFIER
                | LPAREN expression RPAREN
                ;

%%
