#!/usr/bin/env bash
# Compiles the app's pure logic and model files on macOS and asserts known-good values.
# It needs nothing but the Xcode command line tools: no simulator, no signing.
#
#   bash scripts/logic-checks.sh
#   OUT_DIR=.build/logic-checks bash scripts/logic-checks.sh
set -euo pipefail
cd "$(dirname "$0")/.."

SDK="$(xcrun --sdk macosx --show-sdk-path)"
ARCH="$(uname -m)"
OUT_DIR="${OUT_DIR:-$(mktemp -d)}"
mkdir -p "$OUT_DIR"

swiftc \
  -sdk "$SDK" \
  -target "${ARCH}-apple-macosx14.0" \
  -o "$OUT_DIR/logic-checks" \
  "Tools/LogicChecks/main.swift" \
  "Protein Companion/Models/Profile.swift" \
  "Protein Companion/Models/FoodEntry.swift" \
  "Protein Companion/Views/ProfileBindings.swift" \
  "Protein Companion/Core/ProteinTarget.swift" \
  "Protein Companion/Core/FoodDatabase.swift" \
  "Protein Companion/Core/MealEstimator.swift" \
  "Protein Companion/Core/WeeklyReport.swift" \
  "Protein Companion/Core/CSVExport.swift" \
  "Protein Companion/Core/ReminderScheduler.swift"

"$OUT_DIR/logic-checks"
