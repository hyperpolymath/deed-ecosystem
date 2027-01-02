#!/bin/sh
# Fail if any standards-relative path named in spec/README.adoc does not
# exist in hyperpolymath/standards at the pinned commit.
# Usage: sh spec/check-upstream-paths.sh [path-to-README.adoc]
set -eu
readme="${1:-$(dirname "$0")/README.adoc}"
pin=$(grep -oE 'Pin: `[0-9a-f]{40}`' "$readme" | grep -oE '[0-9a-f]{40}' | head -n 1)
if [ -z "$pin" ]; then echo "FAIL: no pin found in $readme" >&2; exit 1; fi
paths=$(grep -oE '`1-formats/[^`]+`' "$readme" | tr -d '`' | sort -u)
if [ -z "$paths" ]; then echo "FAIL: no upstream paths found in $readme" >&2; exit 1; fi
status=0
for p in $paths; do
  url="https://raw.githubusercontent.com/hyperpolymath/standards/$pin/$p"
  if curl -fsI "$url" >/dev/null 2>&1; then echo "OK   $p @ $pin";
  else echo "FAIL $p @ $pin ($url)" >&2; status=1; fi
done
exit $status
