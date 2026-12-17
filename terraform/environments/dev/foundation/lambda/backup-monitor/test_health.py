import unittest
from unittest.mock import Mock, patch
import os
import monitor
from test_monitor import NOW, OLD, NEW, bundle


class HealthTests(unittest.TestCase):
    def test_thresholds(self):
        result = monitor.evaluate(bundle(OLD), NOW)
        for age, warning, critical in [(25200,0,0), (25201,1,0), (43200,1,0), (43201,1,1)]:
            result["BackupAgeSeconds"] = age
            m = monitor.metrics(result, 0, NOW)
            self.assertEqual((m["BackupStale"], m["BackupCritical"]), (warning, critical))

    def test_maintenance(self):
        r = monitor.evaluate([], NOW)
        t = int(NOW.timestamp())
        m = monitor.metrics(r, t + 60, NOW)
        self.assertEqual(m["BackupMonitorHeartbeat"], 1)
        self.assertEqual(m["BackupCritical"], 0)
        self.assertEqual(m["BackupIncomplete"], 0)
        self.assertNotIn("BackupAgeSeconds", m)
        self.assertEqual(monitor.metrics(r, t, NOW)["BackupCritical"], 1)
        with self.assertRaises(ValueError):
            monitor.metrics(r, t + 86401, NOW)

    @patch.dict(os.environ, BACKUP_BUCKET="fixture", BACKUP_ACCOUNT_ID="123456789012", MAINTENANCE="fixture")
    def test_pagination_and_failure(self):
        s3, ssm, cw = Mock(), Mock(), Mock()
        pages = s3.get_paginator.return_value.paginate
        pages.return_value = [{"Contents": bundle(OLD)}, {"Contents": bundle(NEW)[:-1]}]
        ssm.get_parameter.return_value = {"Parameter": {"Value": "0"}}
        with patch("builtins.print"):
            r = monitor.check(s3, ssm, cw, NOW)
        self.assertEqual(r["LastComplete"], OLD)
        values = {v["MetricName"]:v["Value"] for v in cw.put_metric_data.call_args.kwargs["MetricData"]}
        self.assertEqual(values["BackupIncomplete"], 1)
        cw.reset_mock()
        pages.side_effect = PermissionError("AccessDenied")
        with self.assertRaises(PermissionError):
            monitor.check(s3, ssm, cw, NOW)
        cw.put_metric_data.assert_not_called()
