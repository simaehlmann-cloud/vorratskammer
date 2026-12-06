"""Prüft die Zeichenlimits der Store-Texte in docs/STORE-EINTRAG.md.

Aufruf aus dem Repo-Wurzelordner: python3 app/tool/store/store_check.py
"""
import re
import sys

LIMITS = {'Werbetext': 170, 'Promotional text': 170, 'Beschreibung': 4000,
          'Description': 4000, 'Schlüsselwörter': 100, 'Keywords': 100}
INLINE = {'Name': 30, 'Untertitel': 30, 'Subtitle': 30}

text = open('docs/STORE-EINTRAG.md', encoding='utf-8').read()
bad = False
for name, block in re.findall(r"^\*\*([^*\n]+)\*\*[^\n]*\n\n```\n(.*?)\n```", text, re.S | re.M):
    limit = LIMITS.get(name.strip())
    if limit:
        ok = len(block) <= limit
        bad |= not ok
        print(f"{'OK ' if ok else 'ZU LANG'} {name}: {len(block)}/{limit}")
for name, value in re.findall(r"\*\*(Name|Untertitel|Subtitle)\*\* \(30\): `([^`]+)`", text):
    ok = len(value) <= INLINE[name]
    bad |= not ok
    print(f"{'OK ' if ok else 'ZU LANG'} {name}: {len(value)}/30 {value}")
sys.exit(1 if bad else 0)
