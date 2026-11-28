#!/usr/bin/env python3
"""Render the team's native, repository-local Claude Code and Codex files."""
import argparse
import difflib
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TEAM = ROOT / "team"


def settings(name):
    return json.loads((TEAM / "providers" / (name + ".json")).read_text())


def render(provider):
    terms = settings(provider)
    if provider == "codex":
        terms["dispatch"] = (TEAM / "providers/codex-dispatch.md").read_text() + "\n"
    directory = Path("." + provider)
    roles = settings("roles")
    for src in sorted(TEAM.rglob("*.md")):
        group, rel = src.relative_to(TEAM).parts[0], src.relative_to(TEAM).parts[1:]
        if group == "providers":
            continue
        content = re.sub(r"\{\{(\w+)\}\}", lambda m: terms[m[1]], src.read_text())
        dest = directory.joinpath(group, *rel)
        if group == "skills":
            dest = (directory if provider == "claude" else Path(".agents")).joinpath(group, *rel)
            if src.name == "GUIDE-FORMAT.md":
                dest = dest.with_name(terms["format"])
        elif group == "rules":
            dest = directory.joinpath("team", *rel)
        elif group == "agents":
            role = src.stem
            _, front, body = content.split("---\n", 2)
            native = roles[role]
            if provider == "claude":
                extra = [f"model: {native['model']}", f"effort: {native['effort']}"]
                if native.get("omitClaudeMd"):
                    extra.append("omitClaudeMd: true")
                extra.append("tools: " + native["tools"])
                if native.get("verify"):
                    extra.append((TEAM / "providers/claude-verify.yaml").read_text().rstrip())
                content = "---\n" + front + "\n".join(extra) + "\n---\n" + body
            else:
                name = terms["search"] if role == "Explore" else role
                dest = dest.with_name(name + ".toml")
                description = front.split("description: |\n", 1)[1].splitlines()
                profile = terms["models"][name]
                # TOML multiline literal strings keep the full prompt readable.
                if "'''" in body:
                    raise ValueError(f"Unsupported TOML delimiter in {src}")
                content = (f'name = "{name}"\n' +
                           "description = " + json.dumps(" ".join(line.strip() for line in description)) +
                           f'\nmodel = "{profile["model"]}"\nmodel_reasoning_effort = "{profile["effort"]}"\n' +
                           "developer_instructions = " + "'''\n" + body.strip() + "\n'''\n")
        elif group == "output-styles" and provider == "codex":
            dest = directory / "team/plain-english.md"
            content = content.split("---\n", 2)[2].lstrip()
        yield dest, content
    for src in sorted((TEAM / "hooks").glob("*.sh")):
        yield directory / "hooks" / src.name, re.sub(
            r"\{\{(\w+)\}\}", lambda m: terms[m[1]], src.read_text()
        )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    ok = True
    for provider in ("claude", "codex"):
        expected = dict(render(provider))
        for dest, content in expected.items():
            path = ROOT / dest
            if args.check:
                actual = path.read_text() if path.is_file() else ""
                if content != actual:
                    print("".join(difflib.unified_diff(actual.splitlines(True), content.splitlines(True),
                                                       str(dest), "generated")), end="")
                    ok = False
            else:
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(content)
                if dest.suffix == ".sh":
                    path.chmod(0o644 if dest.name == "node-path.sh" else 0o755)
        if args.check:
            # Scan the whole skill tree to detect a removed or renamed skill.
            skills = Path(".claude/skills" if provider == "claude" else ".agents/skills")
            for path in (ROOT / skills).rglob("*"):
                if path.is_file() and path.relative_to(ROOT) not in expected:
                    print("Unexpected generated skill file:", path.relative_to(ROOT))
                    ok = False
            for folder in {dest.parent for dest in expected if dest.parent.name != "hooks"}:
                for path in (ROOT / folder).iterdir():
                    if path.is_file() and path.relative_to(ROOT) not in expected:
                        print("Unexpected generated file:", path.relative_to(ROOT))
                        ok = False
    return int(not ok)


if __name__ == "__main__":
    raise SystemExit(main())
