import datetime as dt
import json
import os

import boto3


TABLE_NAME = os.environ["TABLE_NAME"]
table = boto3.resource("dynamodb").Table(TABLE_NAME)


def handler(event, context):
    """Scheduled cache placeholder for OGD/AGMARKNET and IMD ingestion.

    The production deployment keeps this job server-side so API keys, source
    quirks, and normalization rules never enter the APK. The pilot defaults are
    written with source timestamps and can be replaced by live fetch/normalize
    logic without changing the Flutter API contract.
    """

    now = dt.datetime.now(dt.UTC).isoformat().replace("+00:00", "Z")
    table.put_item(
        Item={
            "pk": "CONTENT_CACHE",
            "sk": f"RUN#{now}",
            "sources": ["Karnataka OGD / AGMARKNET", "IMD"],
            "status": "completed",
            "createdAt": now,
            "summary": json.dumps(
                {
                    "districts": ["Bengaluru Rural", "Mysuru", "Belagavi"],
                    "crops": ["ragi", "paddy", "maize", "tomato", "sugarcane"],
                }
            ),
        }
    )
    return {"ok": True, "createdAt": now}
