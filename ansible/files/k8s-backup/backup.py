#!/usr/bin/env python3
"""BlogApp dev online backup. Default is read-only preflight; --backup uploads."""
import argparse
import base64
import hashlib
import os
from datetime import datetime, timezone
from pathlib import Path
import subprocess
import tempfile

ACCOUNT = "925271162060"
REGION = "ap-southeast-1"
BUCKET = f"blogapp-dev-k8s-backup-{ACCOUNT}-{REGION}"
ROOT = Path("/etc/kubernetes")
KEYS = {
    "etcd": ("21D2F221B4E0262E889910CE23E35AB0511F6321",
             "29f53ddea020a937ec0fa77d6bc6b1eb4781ceb2038d225fa67460b1c26a0893"),
    "recovery": ("9974000D96C3DD647C4605197BEDF40B6A93A626",
                 "96d21b8a99eef3e66b90a29b8c729d31175270d3662a4c19426924aa61b4ab7e"),
}
FILES = """admin.conf super-admin.conf kubelet.conf scheduler.conf controller-manager.conf
audit/audit-policy.yaml kubeadm-init.yaml""".split()
REQUIRED = FILES + """pki/ca.key pki/ca.crt pki/etcd/ca.key pki/etcd/ca.crt
pki/front-proxy-ca.key pki/front-proxy-ca.crt pki/sa.key pki/sa.pub
encryption/secrets.key encryption/encryption-config.yaml manifests/etcd.yaml
manifests/kube-apiserver.yaml manifests/kube-controller-manager.yaml
manifests/kube-scheduler.yaml""".split()


def require(ok, reason):
    if not ok:
        raise RuntimeError(reason)


def run(*args, data=None):
    return subprocess.run(args, check=True, stdout=subprocess.PIPE,
                          timeout=240, input=data).stdout


def validate_identity(arn):
    prefix = f"arn:aws:sts::{ACCOUNT}:assumed-role/blogapp-dev-control-plane/"
    require(arn.startswith(prefix), "Unexpected AWS account or role")


def upload(client, stamp, group, path):
    key = f"scheduled/{group}/{stamp}/{path.name}"
    with path.open("rb") as body:
        digest = hashlib.file_digest(body, "sha256").hexdigest()
        body.seek(0)
        checksum = f"{digest}  {path.name}\n".encode()
        for suffix, content in [("", body), (".sha256", checksum)]:
            sha = bytes.fromhex(digest) if not suffix else hashlib.sha256(checksum).digest()
            client.put_object(Bucket=BUCKET, ExpectedBucketOwner=ACCOUNT,
                              Key=key + suffix, Body=content,
                              ChecksumSHA256=base64.b64encode(sha).decode(),
                              ServerSideEncryption="AES256")

def upload_bundle(client, stamp, encrypted, recovery):
    upload(client, stamp, "etcd", encrypted)
    upload(client, stamp, "recovery", recovery)

    body = (stamp + "\n").encode()
    client.put_object(
        Bucket=BUCKET,
        ExpectedBucketOwner=ACCOUNT,
        Key=f"scheduled/markers/{stamp}/_SUCCESS",
        Body=body,
        ChecksumSHA256=base64.b64encode(
            hashlib.sha256(body).digest()
        ).decode(),
        ServerSideEncryption="AES256",
    )

def backup(session, tmp, write):
    validate_identity(session.client("sts").get_caller_identity()["Arn"])
    for name in REQUIRED:
        file = ROOT / name
        require(file.is_file() and file.stat().st_size, f"Missing {name}")
    for name in FILES + ["pki", "encryption", "manifests"]:
        path = ROOT / name
        require(not path.is_symlink() and not any(p.is_symlink() for p in path.rglob("*")),
                f"Unexpected symlink in {name}")
    cri = ["/usr/local/bin/crictl"]
    ids = run(*cri, "ps", "--name", "^etcd$", "-q").decode().split()
    require(len(ids) == 1, "Expected one running etcd container")
    execute = cri + ["exec", ids[0]]
    ctl = execute + ["etcdctl", "--endpoints=https://127.0.0.1:2379",
                     "--cacert=/etc/kubernetes/pki/etcd/ca.crt",
                     "--cert=/etc/kubernetes/pki/etcd/healthcheck-client.crt",
                     "--key=/etc/kubernetes/pki/etcd/healthcheck-client.key"]
    run(*ctl, "endpoint", "health")
    gpg = ["gpg", "--batch", "--no-options", "--homedir", str(tmp)]
    for group, (fingerprint, digest) in KEYS.items():
        key = (Path(__file__).resolve().parent / (group + ".pub")).read_bytes()
        require(hashlib.sha256(key).hexdigest() == digest, f"Wrong {group} public key")
        run(*gpg, "--import", data=key)
        run(*gpg, "--trust-model", "always", "-r", fingerprint + "!", "-e", data=b"test")
    print("PASS preflight: role, files, etcd health, both recipients", flush=True)
    if not write:
        return
    stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    print("Starting", stamp, flush=True)
    snap = Path("/var/lib/etcd") / f"blogapp-{stamp}.db"
    partial = Path(str(snap) + ".part")
    require(not snap.exists() and not partial.exists(), "Snapshot path in use")
    encrypted = tmp / "etcd.db.gpg"
    archive = tmp / "keys.tar.gz"
    recovery = tmp / "recovery-keys.tar.gz.gpg"
    try:
        run(*ctl, "snapshot", "save", str(snap))
        status = run(*execute, "etcdutl", "snapshot", "status", str(snap), "-w", "table")
        print(status.decode(), flush=True)
        with snap.open("rb") as stream:
            h = hashlib.sha256()
            remaining = snap.stat().st_size - 32
            require(remaining > 0, "Empty snapshot")
            while remaining:
                block = stream.read(min(remaining, 1024 * 1024))
                require(block, "Truncated snapshot")
                h.update(block)
                remaining -= len(block)
            require(h.digest() == stream.read(), "Bad etcd snapshot hash")
        run(*gpg, "--trust-model", "always", "-r", KEYS["etcd"][0] + "!",
            "-o", str(encrypted), "-e", str(snap))
    finally:
        snap.unlink(missing_ok=True)
        partial.unlink(missing_ok=True)
    contents = ["etc/kubernetes/" + n for n in ["pki", "encryption", "manifests"] + FILES]
    run("tar", "-C", "/", "-czf", str(archive), *contents)
    run(*gpg, "--trust-model", "always", "-r", KEYS["recovery"][0] + "!",
        "-o", str(recovery), "-e", str(archive))
    archive.unlink()
    client = session.client("s3")
    upload_bundle(client, stamp, encrypted, recovery)
    print("PASS uploaded four artifacts and success marker BACKUP_ID=" + stamp)


def main():
    import fcntl
    import boto3

    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--backup", action="store_true")
    args = parser.parse_args()
    require(os.geteuid() == 0, "Run as root")
    os.umask(0o077)
    require(run("findmnt", "-no", "FSTYPE", "/run").strip() == b"tmpfs", "Expected tmpfs")
    with open("/run/blogapp-k8s-backup.lock", "a") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)
        with tempfile.TemporaryDirectory(dir="/run", prefix="blogapp-backup-") as directory:
            try:
                backup(boto3.Session(region_name=REGION), Path(directory), args.backup)
            finally:
                subprocess.run(["gpgconf", "--homedir", directory, "--kill", "gpg-agent"],
                               check=False)


if __name__ == "__main__":
    main()

