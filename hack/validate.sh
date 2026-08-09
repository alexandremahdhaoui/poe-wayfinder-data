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
# poe-wayfinder-datagen grows a --validate mode.

set -eu

fail() { echo "validate: $*" >&2; exit 1; }

if command -v jq >/dev/null 2>&1; then
    check_stream() { jq -e . "$1" >/dev/null 2>&1; }
    check_file() { jq -e . "$1" >/dev/null 2>&1; }
elif command -v python3 >/dev/null 2>&1; then
    check_stream() { python3 -c '
import json, sys
for n, line in enumerate(open(sys.argv[1]), 1):
    if not line.strip():
        sys.exit("line %d is empty" % n)
    json.loads(line)
' "$1" 2>/dev/null; }
    check_file() { python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$1" 2>/dev/null; }
else
    fail "no JSON parser found. Install jq."
fi

count=0

# One parser process per file, not one per line. These files hold tens of
# thousands of records and a process per record turned a two second stage into
# a twenty minute one.
for f in data/*/*.ndjson; do
    [ -e "$f" ] || continue

    check_stream "$f" || fail "$f does not hold one JSON object per line"

    grep -c '^[[:space:]]*$' "$f" | grep -qx 0 || fail "$f has a blank line"

    echo "validate: $f has $(wc -l < "$f") records"
    count=$((count + 1))
done

for f in data/*/*.json; do
    [ -e "$f" ] || continue

    check_file "$f" || fail "$f is not valid JSON"

    echo "validate: $f is valid JSON"
    count=$((count + 1))
done

[ "$count" -gt 0 ] || echo "validate: no data files yet"
