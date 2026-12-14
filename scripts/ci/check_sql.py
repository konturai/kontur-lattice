#!/usr/bin/env python3
"""Basic SQL sanity check (no external packages): balanced parentheses and quotes, no leftover merge markers."""
import pathlib
import re
import subprocess
import sys


def strip_sql(text: str) -> str:
    text = re.sub(r'/\*.*?\*/', ' ', text, flags=re.S)
    text = re.sub(r'--[^\n]*', ' ', text)
    text = re.sub(r"\$\$.*?\$\$", ' ', text, flags=re.S)
    return text


def check(path: str) -> list:
    errors = []
    text = pathlib.Path(path).read_text(encoding='utf-8', errors='replace')
    if re.search(r'^(<<<<<<<|>>>>>>>)', text, flags=re.M):
        errors.append('merge conflict marker')
    body = strip_sql(text)
    if body.count("'") % 2:
        errors.append('unbalanced single quotes')
    plain = re.sub(r"'(?:[^']|'')*'", "''", body)
    if plain.count('(') != plain.count(')'):
        errors.append('unbalanced parentheses')
    return errors


def main() -> int:
    files = subprocess.check_output(['git', 'ls-files', '*.sql'], text=True).split()
    bad = 0
    for f in files:
        for e in check(f):
            print(f'{f}: {e}')
            bad += 1
    print(f'checked {len(files)} sql files, {bad} problem(s)')
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
