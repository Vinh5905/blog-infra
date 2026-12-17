import unittest
from datetime import datetime, timezone
from monitor import evaluate, FILES, MARKER

NOW = datetime(2026, 12, 17, 14, tzinfo=timezone.utc)
OLD = "20261217T070000Z"
NEW = "20261217T130000Z"


def bundle(stamp):
    return [{"Key": "scheduled/" + p.format(stamp), "Size": 100}
            for p in (*FILES, MARKER)]


class TestBackup(unittest.TestCase):
    def test_complete(self):
        r = evaluate(bundle(NEW) + bundle(OLD), NOW)
        self.assertEqual((r["BackupComplete"], r["BackupAgeSeconds"]), (1, 3600))

    def test_fallback(self):
        rows = bundle(NEW)
        del rows[3]
        r = evaluate(rows + bundle(OLD), NOW)
        self.assertEqual((r["LatestAttempt"], r["LastComplete"]), (NEW, OLD))
        self.assertEqual((r["BackupComplete"], r["BackupArtifactCount"]), (0, 3))
        self.assertEqual(r["BackupAgeSeconds"], 25200)

    def test_missing_marker(self):
        r = evaluate(bundle(OLD) + bundle(NEW)[:-1], NOW)
        self.assertEqual((r["BackupComplete"], r["InProgress"], r["LastComplete"]), (0, 0, OLD))

    def test_in_progress(self):
        r = evaluate(bundle("20261217T135900Z")[:2] + bundle(OLD), NOW)
        self.assertEqual((r["InProgress"], r["LastComplete"]), (1, OLD))

    def test_empty(self):
        r = evaluate([], NOW)
        self.assertEqual(r["NoCompleteBackup"], 1)
        self.assertIsNone(r["BackupAgeSeconds"])

    def test_zero_size(self):
        rows = bundle(NEW)
        rows[0]["Size"] = 0
        self.assertEqual(evaluate(rows, NOW)["NoCompleteBackup"], 1)

    def test_future(self):
        with self.assertRaises(ValueError):
            evaluate(bundle("20261217T150000Z"), NOW)


if __name__ == "__main__":
    unittest.main()
