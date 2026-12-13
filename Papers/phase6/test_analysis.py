"""Small panels with known effects exercise both levels of the paired bootstrap."""
import unittest
from pathlib import Path
from tempfile import TemporaryDirectory

from analyze import bootstrap, quantile
from replication import results


class BootstrapTests(unittest.TestCase):
    def test_replication_panel_sizes(self):
        for count in (2, 5, 7):
            with self.subTest(count=count):
                panel = [[[(2, -1), (2, -1)]] * 108] * count
                self.assertEqual(bootstrap(panel, 12, 171),
                                 {"CB": [50, 50], "DC": [-25, -25], "DB": [25, 25]})

    def test_incomplete_pair_cannot_produce_an_estimate(self):
        with TemporaryDirectory() as directory:
            with self.assertRaises(FileNotFoundError):
                list(results(Path(directory)))

    def test_reject_inconsistent_cutoff(self):
        with TemporaryDirectory() as directory:
            root = Path(directory)
            (root / "repeats-4-5").mkdir()
            (root / "repeats-4-5/timing.json").write_text('{"elapsed": 15361}')
            (root / "decision.json").write_text(
                '{"elapsed_seconds":15361, "cutoff_seconds":15360, "add_pair":true}')
            with self.assertRaisesRegex(ValueError, "Invalid extension decision"):
                list(results(root))

    def test_four_games_per_group_per_deal(self):
        roots = [[[(1, 2), (1, 2)]] * 2] * 3
        self.assertEqual(bootstrap(roots, 100, 171),
                         {"CB": [25, 25], "DC": [50, 50], "DB": [75, 75]})

    def test_keep_groups_together_while_resampling_deals(self):
        roots = [[[(4, -4), (-4, 4)]]]
        ci = bootstrap(roots, 1000, 171)
        self.assertEqual(ci["CB"], [-100, 100])
        self.assertEqual(ci["DB"], [0, 0])

    def test_resample_whole_repeats(self):
        roots = [[[(effect, 0)] * 2] * 12 for effect in (-4, 4)]
        self.assertEqual(bootstrap(roots, 1000, 171)["DB"], [-100, 100])

    def test_interpolate_percentile(self):
        self.assertEqual(quantile([0, 10, 20], 0.025), 0.5)


if __name__ == "__main__":
    unittest.main()
