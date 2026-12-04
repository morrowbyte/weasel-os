#!/usr/bin/env python3
"""The regenerated Codex context must not recreate daily workflow blockers."""

import runpy
import tempfile
import unittest
from pathlib import Path


SCRIPT = Path(__file__).resolve().parents[1] / "scripts/configure-t3-context.py"


class ContextTest(unittest.TestCase):
    def test_repairs_the_owned_block_and_preserves_surrounding_guidance(self):
        module = runpy.run_path(str(SCRIPT))
        begin, end = module["BEGIN"], module["END"]
        prefix = "A user-maintained prefix.\n\n"
        suffix = "\n\nA user-maintained suffix.\n"
        old = (
            prefix + begin + "\nMissing or stale records require a choice, not a fallback.\n"
            + end + suffix
        )

        with tempfile.TemporaryDirectory() as work:
            home = Path(work) / ".codex"
            home.mkdir()
            path = home / "AGENTS.md"
            path.write_text(old)
            configure = module["configure"]

            self.assertEqual(configure(home, check=True), 1)
            self.assertEqual(path.read_text(), old)
            self.assertEqual(configure(home), 0)

            current = path.read_text()
            actual_prefix, rest = current.split(begin, 1)
            context, actual_suffix = rest.split(end, 1)
            self.assertEqual((actual_prefix, actual_suffix), (prefix, suffix))
            self.assertNotIn("Missing or stale records require a choice", context)
            self.assertIn("do not wait for a daily location answer", context)
            self.assertIn("stopped batch, delegation or temporary resource limit is not a finished task", context)
            self.assertIn("Do not use Blacksmith unless authorized for this task.", context)
            self.assertIn("Name any requested work that remains unfinished", context)
            self.assertIn("process recaps; if asked about exclusions", context)
            self.assertIn("shrink the delivered outcome", context)
            self.assertIn("whole affected user journey in the running product", context)

            self.assertEqual(configure(home, check=True), 0)
            self.assertEqual(configure(home), 0)
            self.assertEqual(path.read_text(), current)


if __name__ == "__main__":
    unittest.main()
