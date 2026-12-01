#!/usr/bin/env bash
set -e

echo "============================================"
echo "    TIDNB Sanity & Quality Verification"
echo "============================================"

echo "Step 1: Checking Dart code formatting..."
dart format --output=none --set-exit-if-changed .

echo "Step 2: Running static code analysis (flutter analyze --fatal-infos --fatal-warnings)..."
flutter analyze --fatal-infos --fatal-warnings

echo "Step 3: Checking architectural guards (pure Dart domain & zero postfix '!' in lib/)..."
if grep -rn "package:flutter/" lib/domain/ >/dev/null 2>&1; then
  echo "ERROR: Flutter dependency found in lib/domain/ (must remain pure Dart)."
  grep -rn "package:flutter/" lib/domain/
  exit 1
fi

python3 - <<'PY'
import pathlib, re, sys

def strip_comments_and_strings(src: str) -> str:
    # Remove multiline strings, single/double quoted strings, and comments while preserving newlines.
    pattern = re.compile(
        r"//[^\n]*|/\*[\s\S]*?\*/|r?'''[\s\S]*?'''|r?\"\"\"[\s\S]*?\"\"\"|r?'(?:\\.|[^'\\])*'|r?\"(?:\\.|[^\"\\])*\""
    )
    return pattern.sub(lambda m: "\n" * m.group(0).count("\n"), src)

violations = []
bang_re = re.compile(r"[A-Za-z0-9_)\]]!(?!=)")
for path in sorted(pathlib.Path("lib").rglob("*.dart")):
    cleaned = strip_comments_and_strings(path.read_text(encoding="utf-8"))
    cleaned = re.sub(r"\bis!", "is_not", cleaned)
    for idx, line in enumerate(cleaned.splitlines(), start=1):
        if bang_re.search(line):
            violations.append(f"{path}:{idx}: {line.strip()}")

if violations:
    print("ERROR: Postfix null-assertion '!' operator found in lib/:")
    for v in violations:
        print(f"  {v}")
    sys.exit(1)
print("Architectural guards passed (pure Dart domain, 0 postfix '!').")
PY

echo "Step 4: Running full test suite with coverage..."
flutter test --coverage

echo "Step 5: Enforcing >= 80% code coverage gate..."
./scripts/coverage.sh --from-existing

echo "============================================"
echo "ALL SANITY CHECKS PASSED SUCCESSFULLY."
echo "============================================"
