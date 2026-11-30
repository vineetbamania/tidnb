#!/usr/bin/env bash
set -e

echo "🔧 Configuring native Git hooks for TIDNB..."

# Make all hooks executable
chmod +x .githooks/*

# Point git core.hooksPath to .githooks directory
git config core.hooksPath .githooks

echo "✅ Git hooks configured successfully!"
echo "Hooks enabled:"
echo "  - pre-commit: checks 'dart format' and 'flutter analyze'"
echo "  - commit-msg: validates Conventional Commits"
echo "  - pre-push:   executes './scripts/verify_sanity.sh'"
