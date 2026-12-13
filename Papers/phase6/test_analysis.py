"""Small panels with known effects exercise both levels of the paired bootstrap."""
import unittest

from analyze import bootstrap, quantile


class BootstrapTests(unittest.TestCase):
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
