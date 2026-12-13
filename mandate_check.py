#!/usr/bin/env python3
"""Mandate checker: mandates must stay generic (task detail lives in the job).

Flags: missing required section, endpoint-like path, HTTP status code,
backticked field name, superlative marketing words.
Exit 0 only when total findings == 0.
"""
import re
import sys
from pathlib import Path

REQUIRED = ["## Owns", "## Picks up work", "## Passes work on", "## Says no when"]
PATTERNS = [
    ("endpoint-path", re.compile(r"(?<![\w.])/(?:api|v\d+|[a-z][a-z0-9_-]*)(?:/[a-z0-9_:\-{}]+)+")),
    ("http-status", re.compile(r"\b(?:GET|POST|PUT|PATCH|DELETE)\b|\b[1-5]\d\d\b(?=\s*(?:OK|error|status|response))")),
    ("backtick-field", re.compile(r"`[a-z][a-z0-9_]*`")),
    ("superlative", re.compile(r"\b(?:best|fastest|perfect|world-class|revolutionary|ultimate|flawless)\b", re.I)),
]

def check(path: Path) -> list[str]:
    text = path.read_text(encoding="utf-8")
    findings = []
    for section in REQUIRED:
        if section not in text:
            findings.append(f"{path.name}: missing section {section!r}")
    for name, pattern in PATTERNS:
        for match in pattern.finditer(text):
            findings.append(f"{path.name}: {name}: {match.group(0)!r}")
    return findings

def main(argv: list[str]) -> int:
    paths = [Path(a) for a in argv[1:]] or sorted(Path("mandates").glob("*.md"))
    if not paths:
        print("no mandate files found")
        return 2
    all_findings: list[str] = []
    for path in paths:
        found = check(path)
        print(f"{path}: {len(found)} findings")
        all_findings.extend(found)
    for finding in all_findings:
        print("FINDING", finding)
    print(f"TOTAL FINDINGS: {len(all_findings)}")
    return 0 if not all_findings else 1

if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
