#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
SCANNER="$ROOT/module/conflict_scan.sh"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT INT TERM

mkdir -p "$TMP/modules/playintegrityfix" "$TMP/modules/unrelated"

set +e
ALWAYSSTRONG_MODULES_DIR="$TMP/modules" \
    MODPATH="$TMP/modules/tricky_store" \
    sh "$SCANNER" "$TMP/conflicts.log"
rc=$?
set -e

[ "$rc" -eq 1 ]
grep -q '^active conflicting module: playintegrityfix$' "$TMP/conflicts.log"
[ ! -e "$TMP/modules/playintegrityfix/disable" ]
[ ! -e "$TMP/modules/playintegrityfix/remove" ]
[ -d "$TMP/modules/playintegrityfix" ]

touch "$TMP/modules/playintegrityfix/disable"
set +e
ALWAYSSTRONG_MODULES_DIR="$TMP/modules" \
    MODPATH="$TMP/modules/tricky_store" \
    sh "$SCANNER" "$TMP/disabled.log"
rc=$?
set -e
[ "$rc" -eq 0 ]

echo "non-destructive conflict scan tests passed"
