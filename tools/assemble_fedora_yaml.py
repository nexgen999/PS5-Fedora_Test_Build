#!/usr/bin/env python3
"""Assemble les YAML Fedora finaux à partir de distros/fedora-src/.

Sources :
  distros/fedora-src/common.yaml             socle commun (paquets, fichiers,
                                             scripts et blocs réutilisables)
  distros/fedora-src/common_gnome_extra.yml  extras GNOME optionnels
  distros/fedora-src/editions/<edition>.yaml un petit fichier par édition

Sorties : distros/fedora/<edition>.yaml (format attendu par build_image.sh et
par les workflows).

Le script ne modifie que distros/fedora/ à partir de distros/fedora-src/ :
les autres distributions et les branches spécialisées ne sont pas touchées.

Usage :
  python3 tools/assemble_fedora_yaml.py
  python3 tools/assemble_fedora_yaml.py --validate
  python3 tools/assemble_fedora_yaml.py --check
  python3 tools/assemble_fedora_yaml.py --only fedora-kde_edition
"""

from __future__ import annotations

import argparse
import copy
import re
import subprocess
import sys
from pathlib import Path

try:
    import yaml
except ImportError:  # pragma: no cover
    yaml = None  # le script principal affiche un message clair

ROOT = Path(__file__).resolve().parent.parent
SRC_DIR = ROOT / "distros" / "fedora-src"
EDITIONS_DIR = SRC_DIR / "editions"
OUT_DIR = ROOT / "distros" / "fedora"

PLACEHOLDER_RE = re.compile(r"\{\{\s*([A-Za-z0-9_]+)\s*\}\}")
# Pas de commentaire d'en-tête : tools/edition_editor.py attend que le YAML
# commence directement par `image:`.
HEADER = ""


class AssemblyError(Exception):
    pass


class Dumper(yaml.SafeDumper):
    pass


def _str_representer(dumper, value):
    style = "|" if "\n" in value else None
    return dumper.represent_scalar("tag:yaml.org,2002:str", value, style=style)


Dumper.add_representer(str, _str_representer)


def load_yaml(path: Path):
    with path.open(encoding="utf-8") as fh:
        return yaml.safe_load(fh) or {}


def dedupe(items):
    seen = set()
    out = []
    for item in items:
        if item not in seen:
            seen.add(item)
            out.append(item)
    return out


def expand(text: str, blocks: dict[str, str], origin: str, stack=()) -> str:
    """Remplace les lignes {{bloc}} par le contenu du bloc, récursivement."""

    def resolve(name):
        if name not in blocks:
            raise AssemblyError(f"{origin}: placeholder inconnu '{{{{{name}}}}}'")
        if name in stack:
            raise AssemblyError(f"{origin}: cycle de blocs : {' -> '.join((*stack, name))}")
        return expand(str(blocks[name]), blocks, origin, (*stack, name))

    out = []
    for line in text.split("\n"):
        stripped = line.strip()
        match = PLACEHOLDER_RE.fullmatch(stripped)
        if match and line == stripped:
            content = resolve(match.group(1))
            if content:
                out.extend(content.split("\n"))
            continue
        out.append(PLACEHOLDER_RE.sub(lambda m: resolve(m.group(1)), line))
    return "\n".join(out).rstrip("\n")


def assemble_edition(edition_path: Path, common: dict) -> tuple[dict, list[str]]:
    edition = load_yaml(edition_path)
    name_hint = edition_path.stem
    blocks = copy.deepcopy(common.get("blocks") or {})
    pkg_extra: list[str] = []

    includes = edition.get("includes") or []
    if isinstance(includes, str):
        includes = [includes]
    for inc in includes:
        inc_path = SRC_DIR / inc
        if not inc_path.is_file():
            raise AssemblyError(f"{name_hint}: include introuvable : {inc}")
        inc_data = load_yaml(inc_path)
        blocks.update(inc_data.get("blocks") or {})
        pkg_extra.extend(inc_data.get("packages_extra") or [])

    blocks.update(edition.get("blocks") or {})
    pkg_extra.extend(edition.get("packages_extra") or [])
    pkg_extra.extend(common.get("packages_extra") or [])

    # Actions : le socle commun définit l'ordre, l'édition peut surcharger
    # un trigger (post-packages, post-files...) ou en ajouter.
    common_actions = common.get("actions") or []
    overrides = {a["trigger"]: a["action"] for a in (edition.get("actions") or [])}
    seen_triggers = set()
    actions = []
    for act in common_actions:
        trigger = act["trigger"]
        seen_triggers.add(trigger)
        script = overrides.get(trigger, act["action"])
        actions.append({"trigger": trigger, "action": expand(script, blocks, f"{name_hint}:{trigger}")})
    for act in edition.get("actions") or []:
        if act["trigger"] not in seen_triggers:
            actions.append(
                {"trigger": act["trigger"], "action": expand(act["action"], blocks, f"{name_hint}:{act['trigger']}")}
            )

    # Paquets : groupes choisis + extras (includes puis édition).
    groups = common.get("package_groups") or {}
    chosen = edition.get("package_groups") or common.get("default_package_groups") or list(groups)
    packages: list[str] = []
    for group in chosen:
        if group not in groups:
            raise AssemblyError(f"{name_hint}: groupe de paquets inconnu '{group}'")
        packages.extend(groups[group])
    packages.extend(pkg_extra)
    packages = dedupe(packages)
    excluded = set(edition.get("packages_exclude") or [])
    if excluded:
        packages = [pkg for pkg in packages if pkg not in excluded]
    if not packages:
        raise AssemblyError(f"{name_hint}: liste de paquets vide")

    image_src = edition.get("image") or {}
    source_src = common.get("image") or {}
    if not image_src.get("name"):
        raise AssemblyError(f"{name_hint}: image.name manquant")
    if not image_src.get("description"):
        raise AssemblyError(f"{name_hint}: image.description manquant")
    image = {
        "name": image_src["name"],
        "distribution": image_src.get("distribution", source_src.get("distribution")),
        "release": str(image_src.get("release", source_src.get("release"))),
        "description": image_src["description"],
        "architecture": image_src.get("architecture", source_src.get("architecture")),
    }
    src = edition.get("source") or common.get("source")
    if not src:
        raise AssemblyError(f"{name_hint}: source manquant")

    pkg_common = common.get("packages") or {}
    result = {
        "image": image,
        "source": copy.deepcopy(src),
        "packages": {
            "manager": pkg_common.get("manager", "dnf"),
            "update": pkg_common.get("update", True),
            "cleanup": pkg_common.get("cleanup", True),
            "sets": [
                {
                    "packages": packages,
                    "action": pkg_common.get("action", "install"),
                }
            ],
        },
        "files": copy.deepcopy(edition.get("files_def") or common.get("files") or []),
        "actions": actions,
    }
    return result, sorted(set(blocks) - set(common.get("blocks") or {}))


def dump_yaml(data: dict) -> str:
    return yaml.dump(
        data,
        Dumper=Dumper,
        sort_keys=False,
        allow_unicode=True,
        width=10000,
        default_flow_style=False,
    )


def _heredoc_errors(script: str, label: str, trigger: str) -> list[str]:
    """Repère les heredocs <<'SCRIPT' non fermés ou qui avalent un autre bloc.

    `bash -n` accepte un heredoc dont le terminateur SCRIPT est très loin :
    tout le script intermédiaire est alors écrit dans le fichier au lieu
    d'être exécuté (c'est ce qui cassait post-files quand un bloc comme
    no_sleep restait ouvert). On signale un heredoc SCRIPT qui contient un
    autre `cat > ... <<'SCRIPT'` ou qui n'est jamais fermé.
    """
    errors: list[str] = []
    lines = script.split("\n")
    opener = re.compile(r"<<-?\s*(['\"]?)([A-Za-z_][A-Za-z0-9_]*)\1")
    script_cat = re.compile(r"^\s*cat\s*>.*<<-?\s*['\"]?SCRIPT['\"]?")
    i = 0
    while i < len(lines):
        match = opener.search(lines[i])
        if not match:
            i += 1
            continue
        delim = match.group(2)
        j = i + 1
        while j < len(lines) and lines[j].strip() != delim:
            if delim == "SCRIPT" and script_cat.match(lines[j]):
                errors.append(
                    f"{label}:{trigger}: heredoc <<'SCRIPT' (ligne {i + 1}) non fermé : "
                    f"il avale un autre script (ligne {j + 1}). Ajouter le bloc "
                    "qui ferme le heredoc (ex. no_sleep_end)."
                )
                break
            j += 1
        if j >= len(lines):
            errors.append(f"{label}:{trigger}: heredoc <<'{delim}' (ligne {i + 1}) jamais fermé")
        i = max(j, i + 1)
    return errors


def validate(data: dict, label: str) -> list[str]:
    errors = []
    try:
        parsed = yaml.safe_load(dump_yaml(data))
    except Exception as exc:  # pragma: no cover
        return [f"{label}: YAML invalide : {exc}"]
    if not isinstance(parsed, dict):
        return [f"{label}: le YAML n'est pas un objet"]
    for key in ("image", "source", "packages", "files", "actions"):
        if key not in parsed:
            errors.append(f"{label}: clé manquante '{key}'")
    scripts = 0
    for act in parsed.get("actions") or []:
        script = act.get("action", "")
        trig = act.get("trigger", "?")
        if PLACEHOLDER_RE.search(script):
            errors.append(f"{label}:{trig}: placeholder non résolu")
        if not script.startswith("#!/bin/bash"):
            errors.append(f"{label}:{trig}: script sans #!/bin/bash")
        proc = subprocess.run(
            ["bash", "-n"],
            input=script,
            text=True,
            capture_output=True,
            check=False,
        )
        scripts += 1
        if proc.returncode != 0:
            errors.append(f"{label}:{trig}: bash -n a échoué : {proc.stderr.strip()}")
        errors.extend(_heredoc_errors(script, label, trig))
    print(f"  {label}: YAML valide, {scripts} scripts bash -n OK")
    return errors


def main() -> int:
    if yaml is None:
        sys.exit("PyYAML est requis : python3 -m pip install pyyaml")
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--only", help="n'assembler qu'une édition (sans .yaml)")
    parser.add_argument("--check", action="store_true", help="vérifier que les sorties sont à jour, sans écrire")
    parser.add_argument("--validate", action="store_true", help="valider les YAML et les scripts bash générés")
    parser.add_argument("--quiet", action="store_true")
    args = parser.parse_args()

    common_path = SRC_DIR / "common.yaml"
    if not common_path.is_file():
        sys.exit(f"Source commune introuvable : {common_path}")
    if not EDITIONS_DIR.is_dir():
        sys.exit(f"Dossier des éditions introuvable : {EDITIONS_DIR}")
    common = load_yaml(common_path)

    edition_files = sorted(EDITIONS_DIR.glob("*.yaml"))
    if not edition_files:
        sys.exit(f"Aucune édition dans {EDITIONS_DIR}")
    if args.only:
        edition_files = [p for p in edition_files if p.stem == args.only]
        if not edition_files:
            sys.exit(f"Édition inconnue : {args.only}")

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    errors: list[str] = []
    changed = 0
    for edition_path in edition_files:
        name = edition_path.stem
        try:
            data, _ = assemble_edition(edition_path, common)
        except AssemblyError as exc:
            errors.append(str(exc))
            continue
        text = HEADER + dump_yaml(data)
        out_path = OUT_DIR / f"{name}.yaml"
        if args.check:
            if not out_path.is_file():
                errors.append(f"{name}: sortie absente ({out_path.relative_to(ROOT)})")
            else:
                current = yaml.safe_load(out_path.read_text(encoding="utf-8"))
                if current != data:
                    errors.append(f"{name}: {out_path.relative_to(ROOT)} n'est pas à jour")
        else:
            old = out_path.read_text(encoding="utf-8") if out_path.is_file() else None
            if old != text:
                out_path.write_text(text, encoding="utf-8")
                changed += 1
        if args.validate:
            errors.extend(validate(data, name))
        elif not args.quiet and not args.check:
            print(f"{name}: OK")

    if errors:
        for err in errors:
            print(f"ERREUR: {err}", file=sys.stderr)
        return 1
    if args.check:
        print(f"OK: {len(edition_files)} YAML Fedora sont à jour.")
    elif not args.quiet:
        print(f"{changed} fichier(s) mis à jour dans {OUT_DIR.relative_to(ROOT)}/")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
