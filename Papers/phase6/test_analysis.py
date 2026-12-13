"""Small panels with known effects exercise both levels of the paired bootstrap."""
import unittest
from pathlib import Path
from tempfile import TemporaryDirectory

from analyze import bootstrap, paired_draws, quantile
from efficiency import metrics
from replication import results


class BootstrapTests(unittest.TestCase):
    def test_costs_follow_repeated_draws(self):
        panels = [[[(1, 2)] * 2], [[(3, 1)] * 2]]
        times = [(10, 20), (30, 40)]
        for ids, cb, dc in paired_draws(panels, 20, 171):
            row = metrics(times, ids, cb, dc)
            self.assertEqual(row["first_min"], 10 + 10 * sum(ids))
            self.assertEqual(cb, 4 + 4 * sum(ids))
            self.assertEqual(dc, 8 - 2 * sum(ids))

    def test_per_cycle_and_hourly_gains(self):
        row = metrics([(60, 120)], [0], 27, 54)
        self.assertEqual(row["gain_difference"], 3.125)
        self.assertEqual(row["per_cycle_difference"], 0)
        self.assertEqual(row["rate_difference"], 0)

    def test_nonpositive_gains_are_retained(self):
        row = metrics([(60, 120)], [0], 0, -54)
        self.assertEqual(row["first_rate"], 0)
        self.assertEqual(row["rate_difference"], -3.125)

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
