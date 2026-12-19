import json
import os
import sys
import unittest
from unittest.mock import patch, Mock
import notify


@patch.dict(os.environ, TOPIC="expected", WEBHOOK_PARAMETER="test")
class TestNotify(unittest.TestCase):
    def setUp(self):
        self.boto = Mock()
        self.ssm = self.boto.client.return_value
        self.ssm.get_parameter.return_value = {"Parameter": {"Value": "https://hooks.slack.com/services/mock/mock/mock"}}
        modules = patch.dict(sys.modules, boto3=self.boto)
        modules.start()
        self.addCleanup(modules.stop)
        opener = patch("notify.urllib.request.build_opener")
        self.http = opener.start().return_value.open
        self.addCleanup(opener.stop)

    def deliver(self, old, new, topic="expected"):
        message = {"AlarmName": "blogapp-dev-backup-DRILL-test", "NewStateValue": new,
                   "OldStateValue": old, "StateChangeTime": "fixture"}
        notify.handler({"Records": [{"Sns": {"TopicArn": topic,
                        "Message": json.dumps(message)}}]}, None)

    def test_initial_ok(self):
        self.deliver("INSUFFICIENT_DATA", "OK")
        self.ssm.get_parameter.assert_not_called()

    def test_wrong_source(self):
        with self.assertRaises(ValueError):
            self.deliver("OK", "ALARM", "other")
        self.http.assert_not_called()

    def test_wrong_host(self):
        self.ssm.get_parameter.return_value = {"Parameter": {"Value": "https://invalid.example/"}}
        with self.assertRaises(ValueError):
            self.deliver("OK", "ALARM")
        self.http.assert_not_called()

    def test_delivery_failure_redacted(self):
        self.http.side_effect = RuntimeError("sensitive")
        with self.assertRaisesRegex(RuntimeError, "^Slack delivery failed$"):
            self.deliver("OK", "ALARM")

    def test_transitions(self):
        reply = self.http.return_value.__enter__.return_value
        reply.status = 200
        reply.read.return_value = b"ok"
        with patch("builtins.print"):
            self.deliver("OK", "ALARM")
            self.deliver("ALARM", "OK")
        self.assertEqual(self.http.call_count, 2)
        self.assertIn(b"[ALARM]", self.http.call_args_list[0].args[0].data)
        self.assertIn(b"[RESOLVED]", self.http.call_args_list[1].args[0].data)
