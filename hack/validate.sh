#!/bin/sh
# Prove every committed data file is well formed.
#
# Cheap on purpose. It catches a truncated or half written build, not a wrong
# value. A wrong value is the builder's problem and is caught by the builder's
# tests.
#
# The JSON check needs a JSON parser. jq is preferred. python3 is the fallback
# so this stage works on a fresh machine, and it is TOOLING and not shipped
# code, which is what the no Python rule is about. Both go away once
# poe-trader-datagen grows a --validate mode.

set -eu

fail() { echo "validate: $*" >&2; exit 1; }

if command -v jq >/dev/null 2>&1; then
    check_stdin() { jq -e . >/dev/null 2>&1; }
    check_file() { jq -e . "$1" >/dev/null 2>&1; }
elif command -v python3 >/dev/null 2>&1; then
    check_stdin() { python3 -c 'import json,sys; json.loads(sys.stdin.read())' 2>/dev/null; }
    check_file() { python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$1" 2>/dev/null; }
else
    fail "no JSON parser found. Install jq."
fi

count=0

for f in data/*.ndjson; do
    [ -e "$f" ] || continue

    line=0
    while IFS= read -r rec; do
        line=$((line + 1))

        [ -n "$rec" ] || fail "$f line $line is empty"

        printf '%s' "$rec" | check_stdin || fail "$f line $line is not valid JSON"
    done < "$f"

    echo "validate: $f has $line records"
    count=$((count + 1))
done

for f in data/*.json; do
    [ -e "$f" ] || continue

    check_file "$f" || fail "$f is not valid JSON"

    echo "validate: $f is valid JSON"
    count=$((count + 1))
done

[ "$count" -gt 0 ] || echo "validate: no data files yet"
