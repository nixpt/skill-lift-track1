#!/usr/bin/env bash
# Pack Track 1 skill set into dist/submission.zip (Kaggle layout).
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIST="${ROOT}/dist"
STAGE="${DIST}/stage"
rm -rf "${STAGE}" "${DIST}/submission.zip"
mkdir -p "${STAGE}/skills"

# Validate frontmatter quickly
python3 - <<PY
from pathlib import Path
import sys
root = Path("${ROOT}/skills")
ok = True
for skill_md in sorted(root.glob("*/SKILL.md")):
    text = skill_md.read_text()
    if not text.startswith("---"):
        print(f"FAIL {skill_md}: missing frontmatter", file=sys.stderr)
        ok = False
        continue
    parts = text.split("---", 2)
    if len(parts) < 3:
        print(f"FAIL {skill_md}: broken frontmatter", file=sys.stderr)
        ok = False
        continue
    fm = parts[1]
    if "name:" not in fm or "description:" not in fm:
        print(f"FAIL {skill_md}: need name+description", file=sys.stderr)
        ok = False
        continue
    print(f"OK  {skill_md.parent.name}")
if not ok:
    raise SystemExit(1)
PY

# Stage: skills/<name>/...
for d in "${ROOT}/skills"/*; do
  [[ -d "$d" ]] || continue
  name="$(basename "$d")"
  mkdir -p "${STAGE}/skills/${name}"
  cp -a "${d}/." "${STAGE}/skills/${name}/"
done

( cd "${STAGE}" && zip -r "${DIST}/submission.zip" skills -x '*/__pycache__/*' '*.pyc' )
echo "Wrote ${DIST}/submission.zip"
unzip -l "${DIST}/submission.zip" | head -40
