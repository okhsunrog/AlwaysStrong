#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)

sh "$ROOT/tests/test_validate_keybox.sh"
sh "$ROOT/tests/test_conflict_scan.sh"

echo "all tests passed"
