"""Check S3 backup inventory and emit health metrics outside the cluster."""
from datetime import datetime, timezone
import os
import json

FMT = "%Y%m%dT%H%M%SZ"
FILES = (
    "etcd/{}/etcd.db.gpg",
    "etcd/{}/etcd.db.gpg.sha256",
    "recovery/{}/recovery-keys.tar.gz.gpg",
    "recovery/{}/recovery-keys.tar.gz.gpg.sha256",
)
MARKER = "markers/{}/_SUCCESS"


def evaluate(objects, now, grace=900):
    """Return latest attempt health and age of the newest complete set."""
    sets = {}
    for obj in objects:
        key = obj["Key"]
        parts = key.split("/")
        if len(parts) != 4 or parts[0] != "scheduled":
            continue
        stamp = parts[2]
        try:
            started = datetime.strptime(stamp, FMT).replace(tzinfo=timezone.utc)
        except ValueError:
            continue
        if started.strftime(FMT) != stamp:
            continue
        if key not in {"scheduled/" + p.format(stamp) for p in (*FILES, MARKER)}:
            continue
        age = int((now - started).total_seconds())
        if age < 0:
            raise ValueError("Backup ID is in the future")
        entries = sets.setdefault(stamp, (age, {}))[1]
        entries[key] = obj["Size"]

    result = {"LatestAttempt": None, "LastComplete": None, "BackupComplete": 0,
              "BackupArtifactCount": 0, "BackupAgeSeconds": None,
              "NoCompleteBackup": 1, "InProgress": 0}
    for stamp in sorted(sets, reverse=True):
        age, entries = sets[stamp]
        count = sum(entries.get("scheduled/" + p.format(stamp), 0) > 0 for p in FILES)
        marker = entries.get("scheduled/" + MARKER.format(stamp), 0) > 0
        complete = marker and count == 4
        if result["LatestAttempt"] is None:
            result.update(LatestAttempt=stamp, BackupArtifactCount=count,
                          BackupComplete=int(complete),
                          InProgress=int(not marker and age < grace))
        if complete:
            result.update(LastComplete=stamp, BackupAgeSeconds=age, NoCompleteBackup=0)
            break
    return result


def metrics(result, until, now):
    # A maintenance lease must be renewed explicitly. Never suppress heartbeat.
    remaining = int(until) - int(now.timestamp())
    if remaining > 86400:
        raise ValueError("Maintenance exceeds 24 hours")
    paused = remaining > 0
    age = result["BackupAgeSeconds"]
    values = {
        "BackupComplete": result["BackupComplete"],
        "BackupArtifactCount": result["BackupArtifactCount"],
        "NoCompleteBackup": result["NoCompleteBackup"],
        "BackupMonitorHeartbeat": 1,
        "MaintenanceMode": int(paused),
        "BackupIncomplete": int(not paused and not result["InProgress"]
                                and not result["BackupComplete"]),
        "BackupStale": int(not paused and age is not None and age > 25200),
        "BackupCritical": int(not paused and (age is None or age > 43200)),
    }
    if age is not None:
        values["BackupAgeSeconds"] = age
    return values


def check(s3, ssm, cw, now):
    pages = s3.get_paginator("list_objects_v2").paginate(
        Bucket=os.environ["BACKUP_BUCKET"],
        ExpectedBucketOwner=os.environ["BACKUP_ACCOUNT_ID"],
        Prefix="scheduled/",
    )
    result = evaluate((item for page in pages for item in page.get("Contents", [])), now)
    until = ssm.get_parameter(Name=os.environ["MAINTENANCE"])["Parameter"]["Value"]
    values = metrics(result, until, now)
    cw.put_metric_data(Namespace="BlogApp/Backup", MetricData=[
        {"MetricName": name, "Value": value,
         "Dimensions": [{"Name": "Environment", "Value": "dev"}],
         "Unit": "Seconds" if name == "BackupAgeSeconds" else "Count"}
        for name, value in values.items()
    ])
    print(json.dumps({**result, **values}))
    return result


def handler(event, context):
    import boto3
    return check(boto3.client("s3"), boto3.client("ssm"), boto3.client("cloudwatch"),
                 datetime.now(timezone.utc))
