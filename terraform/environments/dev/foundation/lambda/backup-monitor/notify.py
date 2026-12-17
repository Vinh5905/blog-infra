"""Forward dev backup alarm transitions to the approved Slack webhook."""
import json
import os
import re
import urllib.request


class NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args):
        return None


def handler(event, context):
    import boto3
    for record in event["Records"]:
        sns = record["Sns"]
        if sns["TopicArn"] != os.environ["TOPIC"]:
            raise ValueError("Wrong topic")
        msg = json.loads(sns["Message"])
        name, state = msg["AlarmName"], msg["NewStateValue"]
        if not re.fullmatch(r"blogapp-dev-backup-[a-zA-Z0-9-]+", name):
            raise ValueError("Unexpected alarm")
        if state not in ("OK", "ALARM") or (state == "OK" and msg["OldStateValue"] != "ALARM"):
            continue
        url = boto3.client("ssm").get_parameter(
            Name=os.environ["WEBHOOK_PARAMETER"], WithDecryption=True)["Parameter"]["Value"]
        if not re.fullmatch(r"https://hooks\.slack\.com/services/[\w-]+/[\w-]+/[\w-]+", url):
            raise ValueError("Invalid Slack endpoint")
        label = "RESOLVED" if state == "OK" else "ALARM"
        text = f"[{label}] {name} | BlogApp dev | {msg['StateChangeTime']}"
        if state == "OK" and name.endswith(("BackupIncomplete", "BackupStale", "BackupCritical")):
            text += " | Check MaintenanceMode and LastComplete before confirming recovery."
        try:
            req = urllib.request.Request(url, json.dumps({"text": text}).encode(),
                                         {"Content-Type": "application/json"})
            with urllib.request.build_opener(NoRedirect).open(req, timeout=6) as response:
                accepted = response.status == 200 and response.read().strip() == b"ok"
        except Exception:
            accepted = False
        if not accepted:
            raise RuntimeError("Slack delivery failed")
        print(f"Slack accepted {label} {name}")
