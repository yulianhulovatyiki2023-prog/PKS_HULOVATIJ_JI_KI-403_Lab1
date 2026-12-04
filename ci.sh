#!/usr/bin/env bash
# Складання та тестування проєкту (Linux / macOS). Викликається з GitHub Actions.
set -euo pipefail
cd "$(dirname "$0")"

cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --config Release
ctest --test-dir build --output-on-failure -C Release
./build/hello
