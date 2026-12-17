import base64
import hashlib
import tempfile
import unittest
from pathlib import Path
from unittest.mock import Mock

import backup


class BackupTests(unittest.TestCase):
    def test_role(self):
        arn = "arn:aws:sts::925271162060:assumed-role/blogapp-dev-control-plane/i-test"
        backup.validate_identity(arn)
        for bad in [arn.replace("control-plane", "worker"), arn.replace("925271162060", "000000000000")]:
            with self.assertRaises(RuntimeError):
                backup.validate_identity(bad)

    def test_public_keys(self):
        for name, (_, digest) in backup.KEYS.items():
            key = Path(__file__).with_name(name + ".pub").read_bytes()
            self.assertEqual(hashlib.sha256(key).hexdigest(), digest)

    def test_objects(self):
        objects = {}

        def put(**args):
            body = args["Body"]
            data = body if isinstance(body, bytes) else body.read()
            self.assertEqual(args["ExpectedBucketOwner"], backup.ACCOUNT)
            self.assertEqual(args["ServerSideEncryption"], "AES256")
            self.assertEqual(base64.b64decode(args["ChecksumSHA256"]), hashlib.sha256(data).digest())
            objects[args["Key"]] = data

        client = Mock()
        client.put_object.side_effect = put
        with tempfile.TemporaryDirectory() as d:
            for group, name in [("etcd", "etcd.db.gpg"), ("recovery", "recovery-keys.tar.gz.gpg")]:
                path = Path(d) / name
                path.write_bytes(b"fixture")
                backup.upload(client, "20261216T120000Z", group, path)
                key = "scheduled/" + group + "/20261216T120000Z/" + name
                self.assertEqual(objects[key], b"fixture")
                self.assertEqual(objects[key + ".sha256"].decode(),
                                 hashlib.sha256(b"fixture").hexdigest() + "  " + name + "\n")
            self.assertEqual(len(objects), 4)
            self.assertEqual(client.put_object.call_count, 4)

    def test_upload_failure(self):
        client = Mock()
        client.put_object.side_effect = [None, RuntimeError("upload failed")]
        with self.assertRaisesRegex(RuntimeError, "upload failed"):
            backup.upload(client, "20261216T120000Z", "etcd", Path(__file__))

    def test_marker_last(self):
        client = Mock()
        stamp = "20261216T120000Z"
        path = Path(__file__)

        backup.upload_bundle(client, stamp, path, path)

        calls = client.put_object.call_args_list

        self.assertEqual(len(calls), 5)
        self.assertEqual(
            calls[-1].kwargs["Key"],
            f"scheduled/markers/{stamp}/_SUCCESS",
        )

    def test_bundle_failure(self):
        for n in range(1, 6):
            with self.subTest(failed_call=n):
                client = Mock()
                client.put_object.side_effect = (
                    [None] * (n - 1)
                    + [RuntimeError("failed")]
                )

                path = Path(__file__)

                with self.assertRaisesRegex(RuntimeError, "failed"):
                    backup.upload_bundle(
                        client,
                        "20261216T120000Z",
                        path,
                        path,
                    )

                self.assertEqual(client.put_object.call_count, n)

                if n < 5:
                    for call in client.put_object.call_args_list:
                        self.assertFalse(
                            call.kwargs["Key"].endswith("/_SUCCESS")
                        )

if __name__ == "__main__":
    unittest.main()
