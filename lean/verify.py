#!/usr/bin/env python3
"""Cold, serial check of the two module sources. Invoke under 'lake env'."""
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile


def imports(roots, here):
    """Resolve public modules along Lean's ordinary search path, without private imports."""
    result = {}
    for root in roots:
        for parent, _, files in os.walk(root):
            available = set(files)
            for filename in sorted(files):
                if not filename.endswith(".olean") or filename + ".private" not in available:
                    continue
                file = Path(parent) / filename
                module = ".".join(file.relative_to(root).with_suffix("").parts)
                if module in result or not re.fullmatch("[a-zA-Z_][a-zA-Z0-9_.]*", module):
                    continue
                if any(filename[:-6] + ext not in available for ext in (".ir.sig", ".ir")):
                    continue  # Let Lean diagnose an incomplete installation if this is imported.
                stem = os.path.relpath(file.with_suffix(""), here)
                result[module] = [[stem + ".olean"], [stem + ".ir.sig", stem + ".ir"]]
    return result


def main():
    source = Path(__file__).resolve().parent
    prefix = subprocess.check_output(["lean", "--print-prefix"], text=True).strip()
    lib = Path(prefix) / "lib" / "lean"
    lean = Path(prefix) / "bin" / "lean"
    ver = subprocess.check_output([lean, "--version"], text=True).strip()
    if "version 4.33.1," not in ver:
        raise SystemExit("Expected Lean 4.33.1; got " + ver)
    paths = [Path(p).resolve() for p in os.environ["LEAN_PATH"].split(os.pathsep) if p]
    public = imports([*paths, lib], source)
    public.pop("ExpTraces", None)
    public.pop("Probe", None)
    with tempfile.TemporaryDirectory() as temp:
        tmp = Path(temp)
        env = dict(os.environ, LEAN_PATH=os.pathsep.join(map(str, [tmp, *paths])))
        for name in ("ExpTraces", "Probe"):
            src = source / (name + ".lean")
            code = src.read_text(encoding="utf-8")
            if not code.startswith("module\n") or "import all " in code:
                raise SystemExit("This replay expects ordinary imports in module files.")
            if re.search(r"\b(sorry|admit|sorryAx|axiom|native_decide|unsafe|implemented_by|run_tac)\b", code):
                raise SystemExit("Unexpected declaration or proof escape in " + src.name)
            setup = tmp / (name + ".setup.json")
            # Do not replace the source header's imports, options or proofs.
            setup.write_text(json.dumps({
                "name": name, "isModule": True, "importArts": {**public, **imports([tmp], source)},
                "options": {}, "plugins": [], "dynlibs": []
            }, separators=(",", ":"), sort_keys=True), encoding="utf-8")
            args = [lean, "-j1", "-DwarningAsError=true", "--setup=" + str(setup)]
            if name == "ExpTraces":
                args.extend(["-o", tmp / "ExpTraces.olean"])
            proc = subprocess.run([*args, src.name], text=True, env=env, cwd=source,
                                  stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
            print(proc.stdout, end="")
            proc.check_returncode()
            if name == "ExpTraces" and proc.stdout.strip():
                raise SystemExit("Unexpected messages in ExpTraces.")
        expected = (source / "axioms.log").read_text(encoding="utf-8")
        requested = re.findall(r"^#print axioms (\S+)$", code, re.M)
        lines = ["'" + n + "' depends on axioms: [propext, Classical.choice, Quot.sound]"
                 for n in requested]
        if (len(set(requested)) != 13 or len(requested) != 13 or
                proc.stdout.splitlines() != lines or proc.stdout != expected):
            raise SystemExit("Unexpected axiom audit.")
    print("PASS: 13 declarations; standard axioms only.")


if __name__ == "__main__":
    main()
