"""Run once with explicit approval for one Slack drill. Uses only synthetic metadata."""
import sys
from datetime import datetime, timezone
from pathlib import Path
import time
import uuid

import boto3

sys.path.insert(0, str(Path(__file__).resolve().parents[1] /
                       "terraform/environments/dev/foundation/lambda/backup-monitor"))
import monitor


def run():
    session = boto3.Session(region_name="ap-southeast-1")
    account = session.client("sts").get_caller_identity()["Account"]
    if account != "925271162060" or sys.argv[1:] != ["--send-drill"]:
        raise SystemExit("Check dev identity and pass --send-drill to notify Slack")
    cw = session.client("cloudwatch")
    topic = f"arn:aws:sns:ap-southeast-1:{account}:blogapp-dev-backup-alerts"
    name = "blogapp-dev-backup-DRILL-" + uuid.uuid4().hex[:8]
    metric = dict(Namespace="BlogApp/BackupDrill", MetricName="BackupIncomplete",
                  Dimensions=[{"Name": "Run", "Value": name}])
    now = datetime.now(timezone.utc)
    stamp = now.strftime(monitor.FMT)
    rows = [{"Key": "scheduled/" + x.format(stamp), "Size": 50}
            for x in (*monitor.FILES, monitor.MARKER)]
    print(name, flush=True)
    cw.put_metric_alarm(AlarmName=name, **metric, EvaluationPeriods=1, Period=10,
                        Statistic="Maximum", Threshold=1,
                        ComparisonOperator="GreaterThanOrEqualToThreshold",
                        TreatMissingData="ignore", AlarmActions=[topic], OKActions=[topic])
    try:
        for objects, expected in [(rows[1:], "ALARM"), (rows, "OK")]:
            value = monitor.metrics(monitor.evaluate(objects, now), 0, now)["BackupIncomplete"]
            for _ in range(30):
                cw.put_metric_data(Namespace=metric["Namespace"], MetricData=[{
                    "MetricName": metric["MetricName"], "Dimensions": metric["Dimensions"],
                    "StorageResolution": 1, "Value": value}])
                time.sleep(6)
                alarm = cw.describe_alarms(AlarmNames=[name])["MetricAlarms"][0]
                if alarm["StateValue"] == expected:
                    print(expected, alarm["StateUpdatedTimestamp"], flush=True)
                    break
            else:
                raise RuntimeError("Timeout waiting for " + expected)
        time.sleep(10)
        for item in cw.describe_alarm_history(AlarmName=name, HistoryItemType="Action")["AlarmHistoryItems"]:
            print(item["HistorySummary"])
    finally:
        cw.delete_alarms(AlarmNames=[name])
        print("Temporary alarm removed")


if __name__ == "__main__":
    run()
