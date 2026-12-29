#!/usr/bin/env python3
"""Rewrites the `ffi.symbols` list in package.blood from every `= "symbol"` in the extern services.

Blood refuses a C call whose symbol is not listed, so this keeps the manifest in step with code.
Run it after adding or changing an `extern service`, then run `scripts/check.sh`.
"""
import pathlib
import re

ROOT = pathlib.Path(__file__).resolve().parent.parent
SOURCES = sorted(ROOT.glob("**/*.blood"))
PATTERN = re.compile(r'fn\s+\w+\([^)]*\)[^=\n]*= "([A-Za-z0-9_]+)"')


def main() -> None:
    symbols: list[str] = []
    for path in SOURCES:
        if "/.blood/" in str(path):
            continue
        for match in PATTERN.finditer(path.read_text()):
            if match.group(1) not in symbols:
                symbols.append(match.group(1))
    body = ",\n".join(f'            "{s}"' for s in symbols)
    manifest = ROOT / "package.blood"
    text = manifest.read_text()
    start = text.index("symbols: [") + len("symbols: [")
    end = text.index("]", start)
    manifest.write_text(text[:start] + "\n" + body + ",\n        " + text[end:])
    print(f"{len(symbols)} symbols written to package.blood")


if __name__ == "__main__":
    main()
