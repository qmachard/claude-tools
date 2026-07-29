#!/usr/bin/env bash
# Validate the marketplace catalog and every plugin in this repository.

set -euo pipefail

cd "$(dirname "$0")/.."

status=0

echo "→ checking JSON syntax"
while IFS= read -r file; do
  if python3 -c "import json,sys; json.load(open(sys.argv[1]))" "$file"; then
    echo "  ok   $file"
  else
    echo "  FAIL $file"
    status=1
  fi
done < <(find .claude-plugin plugins -name '*.json' -not -path '*/node_modules/*')

# Not --strict: the missing `version` field is deliberate (see README, "Versioning")
# and --strict would turn that warning into a failure. Warnings still show up below.
if command -v claude >/dev/null 2>&1; then
  for plugin in plugins/*/; do
    echo "→ claude plugin validate ${plugin%/}"
    claude plugin validate "${plugin%/}" || status=1
  done
else
  echo "→ claude CLI not found, skipping plugin validation"
fi

exit "$status"
