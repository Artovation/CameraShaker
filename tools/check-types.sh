#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

sources=(src tests playground)
python3 - "${sources[@]}" <<'PY'
import json
import re
import sys
from pathlib import Path

if json.loads(Path(".luaurc").read_text()).get("languageMode") != "strict":
    sys.exit("Strict Luau required in .luaurc")

for project in Path("placeConfigs").rglob("*.project.json"):
    workspace = json.loads(project.read_text())["tree"]["Workspace"]
    if workspace.get("$properties", {}).get("LuauTypeCheckMode") != "Strict":
        sys.exit(f"Strict Studio type checking required in {project}")

opt_out = re.compile(r"^\s*--!\s*(nocheck|nonstrict)\b", re.MULTILINE)
for root in map(Path, sys.argv[1:]):
    for path in root.rglob("*"):
        if path.name == ".luaurc":
            if json.loads(path.read_text()).get("languageMode", "strict") != "strict":
                sys.exit(f"Strict Luau required in {path}")
        elif path.suffix in (".lua", ".luau"):
            if opt_out.search(path.read_text(encoding="utf-8-sig")):
                sys.exit(f"Strict Luau required in {path}")
PY

defs=globalTypes.d.luau
revision=a45442ae19fadbd1e64dd2de6ab1d3cdfbecf9df
checksum=9d96801d46f3b8e92c93e1eb99d73d5998560cd9854375de9d71ee9d17cfd347
if ! echo "$checksum  $defs" | shasum -a 256 -c - >/dev/null 2>&1; then
  curl -fsSL "https://raw.githubusercontent.com/JohnnyMorganz/luau-lsp/$revision/scripts/$defs" -o "$defs"
  echo "$checksum  $defs" | shasum -a 256 -c -
fi

rojo sourcemap playground.project.json -o sourcemap.json
luau-lsp analyze --sourcemap sourcemap.json --defs "@roblox=$defs" \
  --ignore '**/Packages/**' --ignore '**/DevPackages/**' "${sources[@]}"
