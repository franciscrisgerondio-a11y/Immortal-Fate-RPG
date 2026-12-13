"""Check the extension schedule and time gate without launching battles."""
import json
import tempfile
import unittest
import zipfile
from pathlib import Path
from unittest.mock import patch

import extend


class ExtensionTests(unittest.TestCase):
    def setUp(self):
        with zipfile.ZipFile(extend.HERE / "evidence.zip") as archive:
            self.plan = json.loads(archive.read("manifest.json"))

    def test_pairs_use_fresh_deals(self):
        seen = set()
        for pair in (None, *extend.PAIRS):
            batches = list(extend.runner.deals(dict(self.plan, extension=pair)))
            seeds = {batch[0]["seed"] for batch in batches}
            self.assertEqual(len(seeds), 432 if pair else 648)
            self.assertTrue(all(len(batch) == 16 for batch in batches))
            self.assertTrue(seen.isdisjoint(seeds))
            seen.update(seeds)

    def test_cutoff_and_failure(self):
        for elapsed, count in [(15359, 2), (15360, 2), (15361, 1), (RuntimeError(), 1)]:
            with tempfile.TemporaryDirectory() as d, patch.object(extend, "OUT", Path(d)), \
                    patch.object(extend.shutil, "which", return_value="godot"), \
                    patch.object(extend.subprocess, "check_output", return_value=self.plan["engine"]), \
                    patch.object(extend.playtest, "source_hash", return_value="test"), \
                    patch.object(extend, "run_pair", side_effect=[elapsed, 1]) as run:
                if isinstance(elapsed, Exception):
                    with self.assertRaises(RuntimeError):
                        extend.main()
                    self.assertFalse((Path(d) / "decision.json").exists())
                else:
                    extend.main()
                self.assertEqual([call.args[0] for call in run.call_args_list], list(range(count)))


if __name__ == "__main__":
    unittest.main()
