#!/usr/bin/env bash
set -e

FROM_EXISTING=0
if [ "${1:-}" = "--from-existing" ]; then
  FROM_EXISTING=1
fi

echo "============================================"
echo "    TIDNB - Code Coverage Runner"
echo "============================================"

if [ "$FROM_EXISTING" -eq 0 ]; then
  # Run tests with coverage
  flutter test --coverage
fi

if [ ! -f "coverage/lcov.info" ]; then
  echo "Error: coverage/lcov.info file was not generated."
  exit 1
fi

# Calculate coverage percentage from lcov.info
total_lines=0
hit_lines=0

while IFS= read -r line; do
  if [[ "$line" =~ ^LF:([0-9]+) ]]; then
    total_lines=$((total_lines + BASH_REMATCH[1]))
  elif [[ "$line" =~ ^LH:([0-9]+) ]]; then
    hit_lines=$((hit_lines + BASH_REMATCH[1]))
  fi
done < coverage/lcov.info

if [ "$total_lines" -gt 0 ]; then
  coverage_pct=$(awk "BEGIN {printf \"%.2f\", ($hit_lines / $total_lines) * 100}")
  echo "Lines Found: $total_lines"
  echo "Lines Hit:   $hit_lines"
  echo "Coverage:    $coverage_pct%"
  echo "============================================"

  # Check threshold >= 80%
  meets_threshold=$(awk "BEGIN {print ($coverage_pct >= 80.0) ? 1 : 0}")
  if [ "$meets_threshold" -eq 1 ]; then
    echo "SUCCESS: Code coverage threshold (>= 80%) met."
  else
    echo "ERROR: Code coverage ($coverage_pct%) is below required 80% threshold."
    exit 1
  fi
else
  echo "Error: No instrumentation lines found."
  exit 1
fi
