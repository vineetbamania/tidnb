#!/usr/bin/env bash
set -e

echo "Running TIDNB test suite..."
flutter test "$@"
