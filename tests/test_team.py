"""Exercise installed teams in disposable Git repositories."""
import json
import os
import re
import subprocess
import tempfile
import tomllib
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
INSTALL = ROOT / "scripts/sync.sh"


def run(*cmd, cwd=None, check=True, **kwargs):
    return subprocess.run(cmd, cwd=cwd, check=check, text=True, capture_output=True, **kwargs)


class TeamTest(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory(prefix="team test ")
        self.addCleanup(temporary.cleanup)
        self.repo = Path(temporary.name) / "project dir"
        run("git", "init", "-q", "-b", "main", self.repo)

    def sync(self, *args, **kwargs):
        return run(INSTALL, *args, self.repo, **kwargs)

    def commit(self):
        run("git", "add", "--", ".", cwd=self.repo)
        run("git", "-c", "user.name=Test", "-c", "user.email=test@example.org",
            "-c", "core.hooksPath=/dev/null", "commit", "-qm", "fixture", cwd=self.repo)

    def test_legacy_and_adding_codex(self):
        self.sync()
        self.assertFalse((self.repo / ".codex").exists())
        self.assertFalse((self.repo / "CLAUDE.md").exists())
        (self.repo / "CLAUDE.md").write_text("Reader: fluent\n")
        (self.repo / ".claude/settings.json").write_text("{}")
        self.commit()
        self.sync("--provider", "codex")
        self.assertIn("Edit CLAUDE.md", (self.repo / "AGENTS.md").read_text())
        self.assertEqual("Reader: fluent\n", (self.repo / "CLAUDE.md").read_text())
        self.assertEqual("{}", (self.repo / ".claude/settings.json").read_text())
        self.commit()
        self.sync()
        self.assertEqual("", run("git", "status", "--porcelain", cwd=self.repo).stdout)

    def test_codex_then_claude(self):
        self.sync("--provider", "codex")
        self.assertFalse((self.repo / ".claude").exists())
        self.assertFalse((self.repo / "CLAUDE.md").exists())
        owner = self.repo / "AGENTS.md"
        owner.write_text("Reader: fluent\n")
        self.commit()
        self.sync()
        self.assertFalse((self.repo / ".claude").exists())
        self.sync("--provider", "claude")
        self.assertEqual("@AGENTS.md\n", (self.repo / "CLAUDE.md").read_text())
        self.assertEqual("Reader: fluent\n", owner.read_text())
        self.assertEqual((self.repo / ".claude/team-version").read_bytes(),
                         (self.repo / ".codex/team-version").read_bytes())

    def test_existing_guides_and_hooks(self):
        for name in ("AGENTS.md", "CLAUDE.md", ".codex/hooks.json"):
            file = self.repo / name
            file.parent.mkdir(exist_ok=True)
            file.write_text("original")
        self.sync("--provider", "both")
        for name in ("AGENTS.md", "CLAUDE.md", ".codex/hooks.json"):
            self.assertEqual("original", (self.repo / name).read_text())

    def test_collision_dirty_and_symlink_preflight(self):
        custom = self.repo / ".codex/agents/builder.toml"
        custom.parent.mkdir(parents=True)
        custom.write_text("custom")
        self.commit()
        self.assertNotEqual(0, self.sync("--provider", "both", check=False).returncode)
        self.assertFalse((self.repo / ".claude").exists())
        self.sync("--provider", "both", "--replace-existing")
        self.commit()
        custom.write_text("dirty")
        self.assertNotEqual(0, self.sync(check=False).returncode)
        self.assertEqual("dirty", custom.read_text())
        custom.unlink()
        custom.symlink_to(self.repo / "AGENTS.md")
        self.assertNotEqual(0, self.sync(check=False).returncode)

    def test_native_discovery_and_references(self):
        self.sync("--provider", "both")
        self.assertEqual("@AGENTS.md\n", (self.repo / "CLAUDE.md").read_text())
        guide = (self.repo / "AGENTS.md").read_text()
        for provider in ("claude", "codex"):
            self.assertIn(f".{provider}/team/RULES.md", guide)
        for location in [".agents/skills", ".claude/skills"]:
            skills = list((self.repo / location).glob("*/SKILL.md"))
            self.assertEqual(9, len(skills))
            for file in skills:
                self.assertIn(f"name: {file.parent.name}\n", file.read_text())
                for ref in re.findall(r"\]\((\./[^)]+)\)", file.read_text()):
                    self.assertTrue((file.parent / ref).is_file(), ref)
        profiles = list((self.repo / ".codex/agents").glob("*.toml"))
        self.assertEqual(11, len(profiles))
        for file in profiles:
            agent = tomllib.loads(file.read_text())
            self.assertEqual(file.stem, agent["name"])
            self.assertTrue(agent["description"] and agent["developer_instructions"])
        for path in [*profiles, *(self.repo / ".agents").rglob("*.md")]:
            self.assertNotRegex(path.read_text(), r"AskUserQuestion|reset --hard|\{\{\w+\}\}")
        config = json.loads((self.repo / ".codex/hooks.json").read_text())["hooks"]
        for groups in config.values():
            for group in groups:
                for hook in group["hooks"]:
                    script = re.search(r'(/\.codex/hooks/[^"]+)', hook["command"])[1]
                    self.assertTrue(os.access(str(self.repo) + script, os.X_OK))
        self.assertEqual("^(builder|tester|debugger|ui-designer)$",
                         config["SubagentStop"][0]["matcher"])

    def test_hook_results(self):
        self.sync("--provider", "codex")
        script = self.repo / ".codex/hooks/verify-on-stop.sh"
        def verify():
            return run(script, input=json.dumps({"cwd": str(self.repo)}), check=False)
        self.assertEqual(0, verify().returncode)
        make = self.repo / "Makefile"
        make.write_text("verify:\n\t@false\nverify-fast:\n\t@true\n")
        self.assertEqual(0, verify().returncode)
        make.write_text("verify:\n\t@echo seeded-error; false\n")
        failure = verify()
        self.assertEqual(2, failure.returncode)
        self.assertIn("seeded-error", failure.stderr)
        from_subfolder = run(script, input=json.dumps({"cwd": str(self.repo / "docs")}), check=False)
        self.assertEqual(2, from_subfolder.returncode)
        make.write_text("verify:\n\t@true\n")
        self.assertEqual(0, verify().returncode)

    def test_update_preserves_local_roles_and_executes_git_hooks(self):
        self.sync("--provider", "both")
        local = self.repo / ".codex/agents/my-project.toml"
        local.write_text("project-specific")
        self.commit()
        self.sync()
        self.assertEqual("project-specific", local.read_text())
        message = self.repo / "message"
        hook = self.repo / ".githooks/commit-msg"
        for name in ("Claude", "Codex"):
            message.write_text(f"Change the tests\n\nCo-authored-by: {name} <bot@example.org>\n")
            self.assertNotEqual(0, run(hook, message, check=False).returncode)
        message.write_text("Check the generated files\n")
        run(hook, message)
        refused = [
            "Co-authored-by: Claude <noreply@anthropic.com>",
            "co-authored-by: Claude Fable 5 <noreply@anthropic.com>",
            "Co-authored-by: Codex <codex@openai.com>",
            "Co-authored-by: GitHub Copilot <copilot@github.com>",
            "Co-authored-by: Someone <bot@anthropic.com>",
            "Co-authored-by:Gemini <gemini@example.com>",
            "\U0001F916 Generated with [Claude Code](https://claude.com/claude-code)",
            "Generated with Claude Code",
            "Generated by ChatGPT",
            "> Generated with Claude Code",
            "- Generated with [Codex]",
            "Generated with Cursor",
        ]
        passed = [
            "Co-authored-by: Claudette Dupont <claudette@example.com>",
            "Co-authored-by: Ada Lovelace <ada@example.com>",
            "Co-authored-by: Sam <sam@geminids.example.com>",
            '"Generated with Claude Code" lines are refused',
            "`Generated with [Claude Code]` is the line the hook refuses",
            "'Generated by ChatGPT' is refused too",
            "The hook refuses a Generated with Claude Code line",
            "Generated with cursor-based pagination",
            "Generated by codexgen from the schema",
            "Generated with the openapi tool",
            "Reviewed with Claude, written by hand",
        ]
        for line in refused:
            message.write_text(f"Change the tests\n\n{line}\n")
            self.assertNotEqual(0, run(hook, message, check=False).returncode, line)
        for line in passed:
            message.write_text(f"Change the tests\n\n{line}\n")
            self.assertEqual(0, run(hook, message, check=False).returncode, line)
        pattern = self.repo / ".githooks/ai-credit.pattern"
        self.assertEqual(1, len(pattern.read_text().splitlines()))
        pattern.unlink()
        self.assertNotEqual(0, run(hook, message, check=False).returncode)

    def test_kept_starter_reports_what_changed(self):
        self.sync()
        workflow = self.repo / "docs/WORKFLOW.md"
        workflow.write_text("the project's own\n")
        self.commit()
        self.assertRegex(self.sync().stdout,
                         r"kept +docs/WORKFLOW\.md \(project-owned; the starter "
                         r"(has not changed|templates/docs/WORKFLOW\.md changed) since ")
        (self.repo / ".claude/team-version").write_text("not-a-commit\n")
        self.commit()
        self.assertIn("docs/WORKFLOW.md (project-owned; compare with templates/docs/WORKFLOW.md)",
                      self.sync().stdout)
        self.assertEqual("the project's own\n", workflow.read_text())

    def test_rollback_failed_publication(self):
        shim = self.repo / "bin"
        shim.mkdir()
        move = shim / "mv"
        move.write_text('#!/bin/sh\ncase "$*" in *"/4.new "*) exit 1 ;; esac\nexec /bin/mv "$@"\n')
        move.chmod(0o755)
        env = {**os.environ, "PATH": str(shim) + ":" + os.environ["PATH"]}
        self.assertNotEqual(0, self.sync("--provider", "both", env=env, check=False).returncode)
        self.assertEqual([], [p for p in self.repo.glob(".codex/**/*") if p.is_file()])
        self.assertFalse((self.repo / ".git/team-sync.lock").exists())
        self.sync("--provider", "both")

    def test_usage_stays_in_its_session(self):
        self.sync("--provider", "codex")
        env = {**os.environ, "XDG_STATE_HOME": str(self.repo / "state"), "CONTEXT_ALERT_TOKENS": "4"}
        def usage(action, sid="main", **fields):
            return run(self.repo / ".codex/hooks/usage.sh", action, env=env,
                       input=json.dumps({"session_id": sid, **fields})).stdout
        usage("record", status="completed", token_usage={"total_tokens": 12})
        usage("record", status="failed", token_usage={"total_tokens": 99})
        usage("record", agent_id="child", status="completed", token_usage={"total_tokens": 40})
        self.assertIn("12 tokens", usage("alert"))
        self.assertEqual("", usage("alert", "other"))
        usage("record", status="completed", token_usage=None)
        self.assertNotIn("tokens", usage("stamp"))
        usage("clear")
        self.assertNotIn("tokens", usage("stamp"))

    def test_writers_require_isolation(self):
        self.sync("--provider", "both")
        self.commit()
        run("git", "switch", "-c", "task", cwd=self.repo)
        head = run("git", "rev-parse", "HEAD", cwd=self.repo).stdout.strip()
        for cwd in [self.repo, self.repo / "docs"]:
            result = run(self.repo / ".codex/run-role", "builder", "--branch", "task", "--base", head,
                         cwd=cwd, input="task", check=False)
            self.assertNotEqual(0, result.returncode)
            self.assertIn("linked worktree", result.stderr)


if __name__ == "__main__":
    unittest.main()
