#!/usr/bin/env bash
# Serialize the build and audit on machines shared by the sprint workers.
set -euo pipefail
cd "$(dirname "$0")"
./locked bash -ec '
  lean --version
  lake build
  lake env lean Audit.lean
' 2>&1 | tee build.log
python3 - <<'PY'
import pathlib
import re

out = pathlib.Path("build.log").read_text()
requested = re.findall(r"^#print axioms (\S+)", pathlib.Path("Audit.lean").read_text(), re.M)
found = dict(re.findall(r"'([^']+)' depends on axioms:\s*\[([^\]]*)\]", out))
if not requested or set(found) != set(requested):
    raise SystemExit("Missing or unexpected axiom report")
allowed = {"propext", "Classical.choice", "Quot.sound"}
for name, axioms in found.items():
    extra = {a.strip() for a in axioms.split(",")} - allowed
    if extra:
        raise SystemExit(f"{name} has unexpected dependencies {extra}")
for file in pathlib.Path(".").glob("*.lean"):
    if re.search(r"\b(sorry|admit|sorryAx|native_decide|axiom)\b", file.read_text()):
        raise SystemExit(f"Unexpected proof escape in {file}")
print(f"{len(found)} declarations passed the axiom audit.")
PY
