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

# The `agents` field takes files, not a directory, so both manifests list every agent
# by name. Catch a new agent that was added to the folder but not declared.
echo "→ checking agent declarations are in sync"
python3 - <<'PY' || status=1
import json, glob, os, sys

on_disk = sorted('./agents/' + os.path.basename(f)
                 for f in glob.glob('plugins/dev-framework/agents/*.md'))
sources = {
    'plugin.json': json.load(open('plugins/dev-framework/.claude-plugin/plugin.json')).get('agents', []),
    'marketplace.json': json.load(open('.claude-plugin/marketplace.json'))['plugins'][0].get('agents', []),
}
ok = True
for name, declared in sources.items():
    missing = set(on_disk) - set(declared)
    extra = set(declared) - set(on_disk)
    if missing or extra:
        ok = False
        for m in sorted(missing):
            print(f"  FAIL {name}: {m} exists but is not declared")
        for e in sorted(extra):
            print(f"  FAIL {name}: {e} is declared but missing on disk")
    else:
        print(f"  ok   {name} ({len(declared)} agents)")
sys.exit(0 if ok else 1)
PY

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
