#!/usr/bin/env python3
"""Independent reference model for the Part II spec: a hand-written lazy lexer
plus a recursive-descent parser (different technique from Flex/Bison).  It is
used only to derive tests/expected/.  Usage: reference_parser.py < input"""
import sys

KW = {"let": "KW_LET", "print": "KW_PRINT", "int": "KW_INT", "if": "KW_IF",
      "else": "KW_ELSE", "for": "KW_FOR", "while": "KW_WHILE"}
TWO = {"==": "EQ", "!=": "NE", "<=": "LE", ">=": "GE"}
ONE = {"=": "ASSIGN", "<": "LT", ">": "GT", "+": "PLUS", "-": "MINUS",
       "*": "STAR", "/": "SLASH", "%": "PERCENT", ";": "SEMICOLON",
       "(": "LPAREN", ")": "RPAREN", "{": "LBRACE", "}": "RBRACE"}
HEX = set("0123456789abcdefABCDEF"); DIG = set("0123456789")
ALPHA = set("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_")
CAND = ALPHA | DIG | {"."}
RELOP = {"EQ", "NE", "LT", "LE", "GT", "GE"}

class Fail(Exception):
    def __init__(self, kind, line, col, reason=""):
        self.kind, self.line, self.col, self.reason = kind, line, col, reason

def lex(s):
    n = len(s); pos = []; line = col = 1
    for ch in s:
        pos.append((line, col))
        if ch == "\n": line, col = line + 1, 1
        else: col += 1
    eof = (line, col)
    def bad(i, why): raise Fail("lex", pos[i][0], pos[i][1], why)
    i = 0
    while i < n:
        c = s[i]
        if c in " \t\r\n": i += 1
        elif s.startswith("//", i):
            while i < n and s[i] != "\n": i += 1
        elif s.startswith("/*", i):
            k = s.find("*/", i + 2)
            if k < 0: bad(i, "unterminated block comment")
            i = k + 2
        elif c == '"':
            op = i; yield ("STRING_BEGIN",) + pos[i]; i += 1
            j = i
            while j < n and s[j] not in '"\r\n': j += 1
            if j > i: yield ("STRING_TEXT",) + pos[i]
            if j >= n or s[j] != '"': bad(op, "unterminated string")
            yield ("STRING_END",) + pos[j]; i = j + 1
        elif c in ALPHA:
            j = i
            while j < n and (s[j] in ALPHA or s[j] in DIG): j += 1
            yield (KW.get(s[i:j], "IDENTIFIER"),) + pos[i]; i = j
        elif c in DIG or (c == "." and i + 1 < n and s[i + 1] in DIG):
            j = i
            while j < n and s[j] in CAND: j += 1
            w = s[i:j]
            ok = all(x in DIG for x in w) or (len(w) > 2 and w[0] == "0" and w[1] in "xX" and all(x in HEX for x in w[2:]))
            if not ok: bad(i, "invalid integer spelling")
            yield ("INT_LITERAL",) + pos[i]; i = j
        elif s[i:i + 2] in TWO: yield (TWO[s[i:i + 2]],) + pos[i]; i += 2
        elif c in ONE: yield (ONE[c],) + pos[i]; i += 1
        else: bad(i, "unexpected character")
    yield ("EOF",) + eof

class P:
    def __init__(self, s): self.g = lex(s); self.t = next(self.g)
    def adv(self): self.t = next(self.g)
    def err(self): raise Fail("syntax", self.t[1], self.t[2])
    def expect(self, k):
        if self.t[0] != k: self.err()
        self.adv()
    def program(self):
        if self.t[0] == "EOF": self.err()
        while self.t[0] != "EOF": self.statement()
    def block(self):
        self.expect("LBRACE")
        while self.t[0] != "RBRACE":
            if self.t[0] == "EOF": self.err()
            self.statement()
        self.adv()
    def statement(self):
        k = self.t[0]
        if k == "LBRACE": self.block()
        elif k == "KW_LET":
            self.adv(); self.expect("IDENTIFIER"); self.expect("ASSIGN"); self.expr(); self.expect("SEMICOLON")
        elif k == "KW_INT":
            self.adv(); self.expect("IDENTIFIER")
            if self.t[0] == "ASSIGN": self.adv(); self.expr()
            self.expect("SEMICOLON")
        elif k == "IDENTIFIER": self.assign(); self.expect("SEMICOLON")
        elif k == "KW_PRINT":
            self.adv(); self.expect("LPAREN")
            if self.t[0] == "STRING_BEGIN":
                self.adv()
                if self.t[0] == "STRING_TEXT": self.adv()
                self.expect("STRING_END")
            else: self.expr()
            self.expect("RPAREN"); self.expect("SEMICOLON")
        elif k == "KW_IF":
            self.adv(); self.expect("LPAREN"); self.cond(); self.expect("RPAREN"); self.block()
            if self.t[0] == "KW_ELSE": self.adv(); self.block()
        elif k == "KW_WHILE":
            self.adv(); self.expect("LPAREN"); self.cond(); self.expect("RPAREN"); self.block()
        elif k == "KW_FOR":
            self.adv(); self.expect("LPAREN"); self.assign(); self.expect("SEMICOLON")
            self.cond(); self.expect("SEMICOLON"); self.assign(); self.expect("RPAREN"); self.block()
        else: self.err()
    def assign(self):
        self.expect("IDENTIFIER"); self.expect("ASSIGN"); self.expr()
    def cond(self):
        self.expr()
        if self.t[0] not in RELOP: self.err()
        self.adv(); self.expr()
    def expr(self):
        self.term()
        while self.t[0] in ("PLUS", "MINUS"): self.adv(); self.term()
    def term(self):
        self.unary()
        while self.t[0] in ("STAR", "SLASH", "PERCENT"): self.adv(); self.unary()
    def unary(self):
        while self.t[0] in ("PLUS", "MINUS"): self.adv()
        k = self.t[0]
        if k in ("INT_LITERAL", "IDENTIFIER"): self.adv()
        elif k == "LPAREN": self.adv(); self.expr(); self.expect("RPAREN")
        else: self.err()

def main():
    s = sys.stdin.buffer.read().decode("latin-1")
    try:
        P(s).program()
    except Fail as f:
        sys.stdout.write("PARSE_ERROR\n")
        if f.kind == "syntax": sys.stderr.write("PARSER_ERROR %d:%d syntax error\n" % (f.line, f.col))
        else: sys.stderr.write("LEX_ERROR %d:%d %s\n" % (f.line, f.col, f.reason))
        sys.exit(1)
    sys.stdout.write("PARSE_OK\n")
main()
