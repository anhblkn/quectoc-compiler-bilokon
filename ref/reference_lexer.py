#!/usr/bin/env python3
"""Independent reference model of the Part I spec (hand-written scanner, no
regular expressions, different algorithm from Flex).  Used only to derive the
EXPECTED outputs in tests/expected/.  Usage: reference_lexer.py < input"""
import sys

KW = {"let": "KW_LET", "print": "KW_PRINT", "int": "KW_INT", "if": "KW_IF",
      "else": "KW_ELSE", "for": "KW_FOR", "while": "KW_WHILE"}
TWO = {"==": "EQ", "!=": "NE", "<=": "LE", ">=": "GE"}
ONE = {"=": "ASSIGN", "<": "LT", ">": "GT", "+": "PLUS", "-": "MINUS",
       "*": "STAR", "/": "SLASH", "%": "PERCENT", ";": "SEMICOLON",
       "(": "LPAREN", ")": "RPAREN", "{": "LBRACE", "}": "RBRACE"}
HEX = set("0123456789abcdefABCDEF")
DIG = set("0123456789")
ALPHA = set("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_")
CAND = ALPHA | DIG | {"."}

def main():
    s = sys.stdin.buffer.read().decode("latin-1")
    n = len(s)
    # position table: (line, col) of every byte index, plus EOF
    pos, line, col = [], 1, 1
    for ch in s:
        pos.append((line, col))
        if ch == "\n": line, col = line + 1, 1
        else: col += 1
    out, err, ntok, nerr = [], [], 0, 0
    def tok(i, j, name):
        nonlocal ntok
        out.append("%d:%d  %s  %s" % (pos[i][0], pos[i][1], name, s[i:j])); ntok += 1
    def bad(i, why):
        nonlocal nerr
        err.append("%d:%d  LEX_ERROR  %s" % (pos[i][0], pos[i][1], why)); nerr += 1
    i = 0
    while i < n:
        c = s[i]
        if c in " \t\r\n": i += 1
        elif s.startswith("//", i):
            while i < n and s[i] != "\n": i += 1
        elif s.startswith("/*", i):
            k = s.find("*/", i + 2)
            if k < 0: bad(i, "unterminated block comment"); i = n
            else: i = k + 2
        elif c == '"':
            tok(i, i + 1, "STRING_BEGIN"); op = i; i += 1
            while True:
                j = i
                while j < n and s[j] not in '"\r\n': j += 1
                if j > i: tok(i, j, "STRING_TEXT")
                i = j
                if i >= n: bad(op, "unterminated string"); break
                if s[i] == '"': tok(i, i + 1, "STRING_END"); i += 1; break
                bad(op, "unterminated string")
                i += 2 if s.startswith("\r\n", i) else 1
                break
        elif c in ALPHA:
            j = i
            while j < n and (s[j] in ALPHA or s[j] in DIG): j += 1
            tok(i, j, KW.get(s[i:j], "IDENTIFIER")); i = j
        elif c in DIG or (c == "." and i + 1 < n and s[i + 1] in DIG):
            j = i
            while j < n and s[j] in CAND: j += 1
            w = s[i:j]
            ok = all(x in DIG for x in w) or \
                 (len(w) > 2 and w[0] == "0" and w[1] in "xX" and all(x in HEX for x in w[2:]))
            if ok: tok(i, j, "INT_LITERAL")
            else: bad(i, "invalid integer spelling")
            i = j
        elif s[i:i + 2] in TWO: tok(i, i + 2, TWO[s[i:i + 2]]); i += 2
        elif c in ONE: tok(i, i + 1, ONE[c]); i += 1
        else: bad(i, "unexpected character"); i += 1
    out.append("%s  tokens=%d  errors=%d" % ("SCAN_OK" if nerr == 0 else "SCAN_ERROR", ntok, nerr))
    sys.stdout.write("\n".join(out) + "\n")
    sys.stderr.write("".join(e + "\n" for e in err))
    sys.exit(0 if nerr == 0 else 1)
main()
