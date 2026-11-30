#!/usr/bin/env bash
set -e

echo "============================================"
echo "    TIDNB Sanity & Quality Verification"
echo "============================================"

echo "Step 1: Checking Dart code formatting..."
dart format --output=none --set-exit-if-changed .

echo "Step 2: Running static code analysis (flutter analyze)..."
flutter analyze

echo "Step 3: Running full test suite with coverage..."
flutter test --coverage

echo "Step 4: Checking coverage stats..."
./scripts/coverage.sh

echo "============================================"
echo "ALL SANITY CHECKS PASSED SUCCESSFULLY."
echo "============================================"
