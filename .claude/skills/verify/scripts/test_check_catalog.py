import json
import subprocess
import tempfile
import unittest
from pathlib import Path

from check_catalog import check


class CheckCatalogTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.entry = {"name": "demo", "source": "./plugins/demo"}
        self.catalog()
        self.manifest("0.1.0")
        self.skill("demo")
        self.git("init", "-q")
        self.git("add", ".")
        self.git("-c", "user.name=t", "-c", "user.email=t@example.com",
                 "-c", "commit.gpgsign=false", "commit", "-qm", "base")

    def git(self, *args):
        subprocess.run(["git", "-C", str(self.root), *args], check=True)

    def write(self, path, text):
        target = self.root / path
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(text)

    def catalog(self):
        self.write(".claude-plugin/marketplace.json", json.dumps({"plugins": [self.entry]}))

    def manifest(self, version):
        self.write("plugins/demo/.claude-plugin/plugin.json",
                   json.dumps({"name": "demo", "version": version}))

    def skill(self, name, body=""):
        self.write("plugins/demo/skills/demo/SKILL.md", f"---\nname: {name}\n---\n{body}")

    def assert_problem(self, text):
        self.assertTrue(any(text in p for p in check(self.root, "HEAD")), text)

    def test_clean_repo_passes(self):
        self.assertEqual(check(self.root, "HEAD"), [])

    def test_change_without_bump_fails(self):
        self.skill("demo", "changed")
        self.assert_problem("not bumped")

    def test_change_with_bump_passes(self):
        self.skill("demo", "changed")
        self.manifest("0.1.10")
        self.assertEqual(check(self.root, "HEAD"), [])

    def test_untracked_file_needs_bump(self):
        self.write("plugins/demo/new.md", "x")
        self.assert_problem("not bumped")

    def test_unlisted_folder_fails(self):
        self.write("plugins/extra/x.md", "x")
        self.assert_problem("extra: folder is not in marketplace.json")

    def test_skill_name_mismatch_fails(self):
        self.skill("other")
        self.assert_problem("must match its folder")

    def test_version_in_catalog_fails(self):
        self.entry["version"] = "0.1.0"
        self.catalog()
        self.assert_problem("plugin.json only")


if __name__ == "__main__":
    unittest.main()
