import base64
import datetime as dt
import json
import os
import re
import uuid

import boto3
import requests
from boto3.dynamodb.conditions import Key
from botocore.exceptions import ClientError


TABLE_NAME = os.environ["TABLE_NAME"]
UPLOAD_BUCKET = os.environ["UPLOAD_BUCKET"]
BEDROCK_MODEL_ID = os.environ.get("BEDROCK_MODEL_ID", "")
BEDROCK_GUARDRAIL_ID = os.environ.get("BEDROCK_GUARDRAIL_ID", "")
BEDROCK_GUARDRAIL_VERSION = os.environ.get("BEDROCK_GUARDRAIL_VERSION", "DRAFT")
SARVAM_API_KEY = os.environ.get("SARVAM_API_KEY", "")
AI_DAILY_QUOTA = int(os.environ.get("AI_DAILY_QUOTA", "10"))

dynamodb = boto3.resource("dynamodb")
table = dynamodb.Table(TABLE_NAME)
s3 = boto3.client("s3")
textract = boto3.client("textract")
bedrock = boto3.client("bedrock-runtime")

FARM = {
    "farmId": "farm-ka-001",
    "crop": "Tomato",
    "village": "Hunsur",
    "areaAcres": 3.5,
    "health": {
        "overall": 82,
        "soil": 21,
        "season": 19,
        "growth": 20,
        "weather": 22,
    },
    "weather": {
        "temperatureC": 27,
        "condition": "Cloudy with light rain",
        "rainChance": 65,
        "humidity": 72,
    },
    "alerts": [
        {
            "id": "alert-weather-1",
            "title": "Thunderstorm advisory",
            "message": "Avoid spraying and clear drainage channels.",
            "severity": "warning",
        }
    ],
    "harvestDays": 16,
}

MARKET_QUOTES = [
    {
        "id": "quote-mysuru",
        "crop": "Tomato",
        "mandi": "Mysuru APMC",
        "district": "Mysuru",
        "modalPrice": 1850,
        "distanceKm": 44.0,
        "transportCost": 140,
        "netRealization": 1710,
        "source": "Karnataka OGD / AGMARKNET",
        "updatedAt": "2026-06-07T05:30:00Z",
    },
    {
        "id": "quote-bengaluru",
        "crop": "Tomato",
        "mandi": "Binny Mill APMC",
        "district": "Bengaluru Rural",
        "modalPrice": 2030,
        "distanceKm": 168.0,
        "transportCost": 390,
        "netRealization": 1640,
        "source": "Karnataka OGD / AGMARKNET",
        "updatedAt": "2026-06-07T05:30:00Z",
    },
]

MARKET = {
    "crop": "Tomato",
    "mandi": "Mysuru APMC",
    "currentPrice": 1850,
    "forecastPrice": 1920,
    "netRealization": 1710,
    "advice": (
        "Mysuru currently has the best estimated net realization after "
        "transport. Confirm the current quote before dispatch."
    ),
    "history": [
        {"label": "Mon", "price": 1640},
        {"label": "Tue", "price": 1690},
        {"label": "Wed", "price": 1750},
        {"label": "Thu", "price": 1730},
        {"label": "Fri", "price": 1790},
        {"label": "Sat", "price": 1810},
        {"label": "Today", "price": 1850},
    ],
    "quotes": MARKET_QUOTES,
}

WEATHER = [
    {
        "id": "weather-mysuru",
        "district": "Mysuru",
        "summary": (
            "Thunderstorms with gusty winds are possible this evening. "
            "Avoid spraying and secure harvested produce."
        ),
        "severity": "warning",
        "validUntil": "2026-06-08T06:00:00Z",
        "source": "India Meteorological Department",
        "updatedAt": "2026-06-07T06:00:00Z",
    }
]

ALERTS = [
    {
        "id": "pilot-alert-1",
        "type": "weather",
        "title": "Thunderstorm advisory",
        "message": "Avoid pesticide spraying and clear drainage channels.",
        "severity": "warning",
        "target": "/farm",
        "createdAt": "2026-06-07T06:00:00Z",
        "source": "IMD",
        "isRead": False,
        "isStale": False,
    },
    {
        "id": "pilot-alert-2",
        "type": "market",
        "title": "Tomato price moved up",
        "message": "Mysuru modal price is Rs 1,850/quintal.",
        "severity": "info",
        "target": "/market",
        "createdAt": "2026-06-07T05:30:00Z",
        "source": "Karnataka OGD / AGMARKNET",
        "isRead": False,
        "isStale": False,
    },
]

DEFAULT_TASKS = [
    {
        "id": "task-drainage",
        "title": "Clear drainage channels",
        "category": "irrigation",
        "dueAt": "2026-06-07T11:30:00Z",
        "status": "open",
        "source": "IMD weather advisory",
        "updatedAt": "2026-06-07T06:05:00Z",
        "notes": "Prioritize the low-lying north edge.",
    }
]

SCHEMES = [
    {
        "id": "fruits-karnataka",
        "name": "FRUITS Farmer Registration",
        "benefit": "Single farmer identity for Karnataka benefits",
        "eligibility": "Registration recommended",
        "description": "Keep Aadhaar, RTC and bank details ready.",
        "sourceUrl": "https://fruits.karnataka.gov.in/",
    },
    {
        "id": "pmfby",
        "name": "PM Fasal Bima Yojana",
        "benefit": "Notified crop insurance protection",
        "eligibility": "Check notified crop and season",
        "description": "Review the district notification and deadline.",
        "sourceUrl": "https://pmfby.gov.in/",
    },
]

LEARNING = [
    {
        "id": "learn-tomato",
        "title": "Tomato leaf disease identification",
        "summary": "Kannada audio guide for safe field inspection.",
        "durationMinutes": 7,
        "type": "Offline audio",
        "url": "https://icar.gov.in/",
    },
    {
        "id": "learn-market",
        "title": "Compare mandi net returns",
        "summary": "Use distance and transport cost before deciding.",
        "durationMinutes": 5,
        "type": "Offline guide",
        "url": "https://karnataka.data.gov.in/",
    },
]


def handler(event, context):
    try:
        method = event["httpMethod"]
        path = event["path"]
        claims = (
            event.get("requestContext", {})
            .get("authorizer", {})
            .get("claims", {})
        )
        user_id = claims.get("sub", "unknown")

        if method == "GET" and path == "/v1/dashboard":
            return _ok(
                {
                    "profile": _get_profile(user_id, claims),
                    "farm": FARM,
                    "market": MARKET,
                    "schemes": SCHEMES,
                    "weatherAdvisories": WEATHER,
                }
            )
        if method == "GET" and path.startswith("/v1/farms/"):
            return _ok(FARM)
        if method == "GET" and path == "/v1/mandi-prices":
            return _ok(MARKET)
        if method == "GET" and path == "/v1/schemes/matches":
            return _ok({"items": SCHEMES})
        if method == "GET" and path == "/v1/learning":
            return _ok({"items": LEARNING})
        if method == "GET" and path == "/v1/profile":
            return _ok(_get_profile(user_id, claims))
        if method == "PUT" and path == "/v1/profile":
            return _put_profile(user_id, _body(event))
        if method == "POST" and path == "/v1/uploads/presign":
            return _presign(user_id, _body(event))
        if method == "POST" and path == "/v1/diagnoses":
            _consume_ai_quota(user_id)
            return _diagnose(user_id, _body(event))
        if method == "POST" and path == "/v1/copilot/messages":
            _consume_ai_quota(user_id)
            return _copilot(user_id, _body(event))
        if method == "POST" and path == "/v1/assistant/messages":
            _consume_ai_quota(user_id)
            return _assistant_alias(user_id, _body(event))
        if method == "POST" and path == "/v1/speech/transcriptions":
            return _transcribe(user_id, _body(event))
        if method == "POST" and path == "/v1/speech/synthesis":
            return _synthesize(_body(event))
        if method == "GET" and path == "/v1/alerts":
            return _get_alerts(user_id)
        if method == "PATCH" and path.startswith("/v1/alerts/"):
            return _read_alert(user_id, path.rsplit("/", 1)[-1])
        if method == "GET" and path == "/v1/tasks":
            return _get_tasks(user_id)
        if method == "POST" and path == "/v1/tasks":
            return _put_task(user_id, _body(event))
        if method == "PATCH" and path.startswith("/v1/tasks/"):
            return _put_task(user_id, _body(event))
        if method == "POST" and path == "/v1/devices":
            return _register_device(user_id, _body(event))
        if method == "POST" and path == "/v1/feedback":
            return _put_user_record(user_id, "FEEDBACK", _body(event))
        if method == "POST" and path == "/v1/expert-cases":
            return _create_expert_case(user_id, _body(event))
        if method == "GET" and path.startswith("/v1/expert-cases/"):
            return _get_farmer_case(user_id, path.rsplit("/", 1)[-1])
        if method == "GET" and path == "/v1/content/sync":
            return _content_sync(user_id)
        if path.startswith("/v1/expert/"):
            _require_expert(claims)
            if method == "GET" and path == "/v1/expert/cases":
                return _expert_cases()
            if method == "PATCH" and re.fullmatch(
                r"/v1/expert/cases/[^/]+", path
            ):
                return _update_expert_case(
                    path.rsplit("/", 1)[-1], _body(event)
                )
            if method == "POST" and path.endswith("/notes"):
                case_id = path.split("/")[-2]
                return _add_expert_note(case_id, _body(event))
        if method == "POST" and path == "/v1/scheme-applications":
            return _apply_for_scheme(user_id, _body(event))
        return _response(404, {"message": "Route not found"})
    except ValueError as error:
        return _response(400, {"message": str(error)})
    except PermissionError:
        return _response(403, {"message": "Expert access required"})
    except requests.RequestException as error:
        print(json.dumps({"providerError": str(error)}))
        return _response(502, {"message": "Speech provider request failed"})
    except ClientError as error:
        if error.response["Error"]["Code"] == "ConditionalCheckFailedException":
            return _response(429, {"message": "Daily AI quota reached"})
        print(json.dumps({"awsError": str(error)}))
        return _response(502, {"message": "AWS service request failed"})
    except Exception as error:
        print(json.dumps({"unhandled": str(error)}))
        return _response(500, {"message": "Internal server error"})


def _body(event):
    raw = event.get("body") or "{}"
    if event.get("isBase64Encoded"):
        raw = base64.b64decode(raw).decode("utf-8")
    value = json.loads(raw)
    if not isinstance(value, dict):
        raise ValueError("JSON object required")
    return value


def _default_profile(user_id, claims):
    return {
        "id": user_id,
        "name": "Farmer",
        "phone": claims.get("phone_number", ""),
        "district": "Mysuru",
        "state": "Karnataka",
        "farmSizeAcres": 3.5,
        "primaryCrop": "Tomato",
        "languageCode": "kn",
    }


def _get_profile(user_id, claims):
    result = table.get_item(
        Key={"pk": f"USER#{user_id}", "sk": "PROFILE"},
        ConsistentRead=True,
    )
    item = result.get("Item")
    return item["profile"] if item else _default_profile(user_id, claims)


def _put_profile(user_id, profile):
    profile["id"] = user_id
    table.put_item(
        Item={
            "pk": f"USER#{user_id}",
            "sk": "PROFILE",
            "profile": profile,
            "updatedAt": _now(),
        }
    )
    return _ok(profile)


def _presign(user_id, body):
    purpose = re.sub(r"[^a-z0-9-]", "", body.get("purpose", "upload").lower())
    content_type = body.get("contentType", "image/jpeg")
    extensions = {
        "crop-diagnosis": ("jpg", "image/jpeg"),
        "scheme-document": ("jpg", "image/jpeg"),
        "voice-query": ("m4a", "audio/mp4"),
    }
    if purpose not in extensions:
        raise ValueError("Unsupported upload purpose")
    extension, expected_type = extensions[purpose]
    if content_type != expected_type:
        raise ValueError("Unsupported content type")
    key = f"{user_id}/{purpose}/{uuid.uuid4()}.{extension}"
    upload_url = s3.generate_presigned_url(
        "put_object",
        Params={
            "Bucket": UPLOAD_BUCKET,
            "Key": key,
            "ContentType": content_type,
        },
        ExpiresIn=300,
    )
    return _ok({"uploadUrl": upload_url, "objectKey": key, "expiresIn": 300})


def _validate_object_key(user_id, object_key, purpose=None):
    prefix = f"{user_id}/{purpose}/" if purpose else f"{user_id}/"
    if not object_key or not object_key.startswith(prefix):
        raise ValueError("Invalid object key")


def _diagnose(user_id, body):
    object_key = body.get("objectKey", "")
    _validate_object_key(user_id, object_key, "crop-diagnosis")
    if not BEDROCK_MODEL_ID:
        return _ok(
            {
                "disease": "Possible early blight",
                "severity": "Medium",
                "confidence": 0.74,
                "treatments": [
                    "Remove badly affected leaves from the field.",
                    "Avoid overhead irrigation.",
                    "Ask an agronomist before applying a fungicide.",
                ],
                "imageQuality": "Good",
                "safetyWarning": (
                    "Confirm label, dose and pre-harvest interval before "
                    "using any chemical."
                ),
                "requiresExpert": True,
            }
        )
    image = s3.get_object(Bucket=UPLOAD_BUCKET, Key=object_key)["Body"].read()
    content = [
        {
            "type": "image",
            "source": {
                "type": "base64",
                "media_type": "image/jpeg",
                "data": base64.b64encode(image).decode("ascii"),
            },
        },
        {
            "type": "text",
            "text": (
                "Analyze a Karnataka pilot crop image. Return only JSON with "
                "disease, severity, confidence, treatments, imageQuality, "
                "safetyWarning, and requiresExpert. Do not recommend a "
                "chemical product or dose. Escalate uncertainty."
            ),
        },
    ]
    return _ok(_extract_json(_invoke_bedrock(content, 700)))


def _copilot(user_id, body):
    request_id = str(body.get("id") or uuid.uuid4())
    text = str(body.get("text", "")).strip()
    language = str(body.get("languageCode", "kn"))
    if not text:
        raise ValueError("Message is required")
    existing = table.get_item(
        Key={"pk": f"USER#{user_id}", "sk": f"COPILOT#{request_id}"}
    ).get("Item")
    if existing:
        return _ok(existing["response"])

    context = body.get("context", {})
    risky = bool(
        re.search(
            r"\b(pesticide|fungicide|dose|spray|mix|poison)\b",
            text,
            re.IGNORECASE,
        )
    )
    if BEDROCK_MODEL_ID:
        prompt = (
            "You are a farm copilot for a Karnataka pilot covering ragi, "
            "paddy, maize, tomato and sugarcane in Bengaluru Rural, Mysuru "
            "and Belagavi. Answer only from the supplied curated context. "
            "Never invent a market price, weather warning, scheme rule, "
            "disease diagnosis, pesticide or dose. Chemical recommendations "
            "are prohibited unless supplied in reviewedAllowedChemicals. "
            "Return JSON: text, confidence (0-1), suggestions (list). "
            f"Reply in language code {language}. Question: {text}. "
            f"Context: {json.dumps(context, ensure_ascii=False)}"
        )
        parsed = _extract_json(_invoke_bedrock(prompt, 650))
        answer = str(parsed.get("text", "")).strip()
        confidence = float(parsed.get("confidence", 0.5))
        suggestions = list(parsed.get("suggestions", []))[:3]
    else:
        answer, confidence, suggestions = _curated_answer(text, language)

    if risky:
        confidence = min(confidence, 0.55)
        answer += _safety_suffix(language)

    response = {
        "id": request_id,
        "question": text,
        "text": answer,
        "confidence": confidence,
        "sources": _copilot_sources(text),
        "actions": [
            {
                "id": "create-reminder",
                "type": "create_task",
                "label": _label(language, "reminder"),
                "target": "/tasks",
                "payload": {"category": "inspection"},
            },
            {
                "id": "request-expert",
                "type": "expert",
                "label": _label(language, "expert"),
                "target": "/expert-case",
                "payload": {},
            },
        ],
        "suggestions": suggestions,
        "createdAt": _now(),
        "isOffline": False,
        "isStale": False,
    }
    table.put_item(
        Item={
            "pk": f"USER#{user_id}",
            "sk": f"COPILOT#{request_id}",
            "response": response,
            "createdAt": _now(),
        }
    )
    return _ok(response)


def _assistant_alias(user_id, body):
    request = {
        "id": f"assistant-{uuid.uuid4()}",
        "text": body.get("text", ""),
        "languageCode": body.get("languageCode", "kn"),
        "context": {},
    }
    copilot = json.loads(_copilot(user_id, request)["body"])
    return _ok(
        {
            "id": copilot["id"],
            "text": copilot["text"],
            "isUser": False,
            "createdAt": copilot["createdAt"],
        }
    )


def _curated_answer(text, language):
    weather_words = ("weather", "rain", "ಮಳೆ", "ಹವಾಮಾನ", "बारिश", "मौसम")
    asks_weather = any(word in text.lower() for word in weather_words)
    if asks_weather:
        answer = {
            "kn": (
                "ಇಂದು ಸಂಜೆ ಮೈಸೂರು ಜಿಲ್ಲೆಯಲ್ಲಿ ಗುಡುಗು ಸಹಿತ ಮಳೆಯ ಸಾಧ್ಯತೆ ಇದೆ. "
                "ಸಿಂಪಡಣೆ ಮಾಡಬೇಡಿ ಮತ್ತು ನೀರು ಹರಿಯುವ ಕಾಲುವೆ ತೆರವುಗೊಳಿಸಿ."
            ),
            "hi": (
                "आज शाम मैसूर जिले में गरज के साथ बारिश संभव है। "
                "छिड़काव न करें और जल निकासी साफ रखें।"
            ),
            "en": (
                "Thunderstorms are possible in Mysuru this evening. Avoid "
                "spraying and clear field drainage."
            ),
        }.get(language, "")
        return answer, 0.9, []
    answer = {
        "kn": (
            "ಮೈಸೂರು ಎಪಿಎಂಸಿಯಲ್ಲಿ ಟೊಮೇಟೊ ಮಾದರಿ ಬೆಲೆ ₹1,850/ಕ್ವಿಂಟಲ್. "
            "ಸಾಗಣೆ ನಂತರ ಅಂದಾಜು ನಿವ್ವಳ ₹1,710. ಕಳುಹಿಸುವ ಮೊದಲು ದರ ದೃಢಪಡಿಸಿ."
        ),
        "hi": (
            "मैसूर एपीएमसी में टमाटर का मॉडल भाव ₹1,850/क्विंटल है। "
            "परिवहन के बाद अनुमानित शुद्ध मूल्य ₹1,710 है।"
        ),
        "en": (
            "Mysuru APMC reports a tomato modal price of Rs 1,850/quintal. "
            "Estimated net realization after transport is Rs 1,710."
        ),
    }.get(language, "")
    return answer, 0.88, []


def _copilot_sources(text):
    if any(word in text.lower() for word in ("weather", "rain", "ಮಳೆ", "बारिश")):
        return [
            {
                "id": "imd-mysuru",
                "title": "Mysuru district weather advisory",
                "source": "India Meteorological Department",
                "publishedAt": "2026-06-07T06:00:00Z",
                "url": "https://mausam.imd.gov.in/",
                "isStale": False,
            }
        ]
    return [
        {
            "id": "ogd-mysuru-tomato",
            "title": "Daily mandi prices - Mysuru APMC",
            "source": "Karnataka OGD / AGMARKNET",
            "publishedAt": "2026-06-07T05:30:00Z",
            "url": "https://karnataka.data.gov.in/",
            "isStale": False,
        }
    ]


def _safety_suffix(language):
    return {
        "kn": " ರಾಸಾಯನಿಕ ಬಳಸುವ ಮೊದಲು ತಜ್ಞರ ಪರಿಶೀಲನೆ ಅಗತ್ಯ.",
        "hi": " रसायन लगाने से पहले विशेषज्ञ की पुष्टि जरूरी है।",
        "en": " Expert confirmation is required before chemical use.",
    }.get(language, "")


def _label(language, kind):
    labels = {
        "kn": {"reminder": "ಜ್ಞಾಪನೆ ರಚಿಸಿ", "expert": "ತಜ್ಞರ ಸಹಾಯ ಕೇಳಿ"},
        "hi": {"reminder": "रिमाइंडर बनाएं", "expert": "विशेषज्ञ से पूछें"},
        "en": {"reminder": "Create reminder", "expert": "Request expert"},
    }
    return labels.get(language, labels["en"])[kind]


def _transcribe(user_id, body):
    object_key = str(body.get("objectKey", ""))
    _validate_object_key(user_id, object_key, "voice-query")
    language = _language_code(body.get("languageCode", "kn"))
    try:
        audio = s3.get_object(Bucket=UPLOAD_BUCKET, Key=object_key)["Body"].read()
        if not SARVAM_API_KEY:
            return _ok({"text": _mock_transcript(language)})
        response = requests.post(
            "https://api.sarvam.ai/speech-to-text",
            headers={"api-subscription-key": SARVAM_API_KEY},
            files={"file": ("voice.m4a", audio, "audio/mp4")},
            data={
                "model": "saaras:v3",
                "mode": "transcribe",
                "language_code": language,
            },
            timeout=25,
        )
        response.raise_for_status()
        return _ok({"text": response.json()["transcript"]})
    finally:
        s3.delete_object(Bucket=UPLOAD_BUCKET, Key=object_key)


def _synthesize(body):
    text = str(body.get("text", "")).strip()[:2500]
    if not text:
        raise ValueError("Text is required")
    if not SARVAM_API_KEY:
        return _ok({"audioBase64": ""})
    response = requests.post(
        "https://api.sarvam.ai/text-to-speech",
        headers={
            "api-subscription-key": SARVAM_API_KEY,
            "Content-Type": "application/json",
        },
        json={
            "text": text,
            "target_language_code": _language_code(
                body.get("languageCode", "kn")
            ),
            "speaker": "shubh",
            "pace": 0.95,
            "speech_sample_rate": 24000,
            "model": "bulbul:v3",
            "output_audio_codec": "wav",
        },
        timeout=25,
    )
    response.raise_for_status()
    audios = response.json().get("audios", [])
    return _ok({"audioBase64": audios[0] if audios else ""})


def _language_code(value):
    return {"kn": "kn-IN", "hi": "hi-IN", "en": "en-IN"}.get(
        str(value), str(value)
    )


def _mock_transcript(language):
    return {
        "kn-IN": "ಇಂದು ಮಳೆ ಬರುತ್ತದೆಯೇ?",
        "hi-IN": "क्या आज बारिश होगी?",
        "en-IN": "Will it rain today?",
    }.get(language, "Will it rain today?")


def _get_alerts(user_id):
    read_items = table.query(
        KeyConditionExpression=Key("pk").eq(f"USER#{user_id}")
        & Key("sk").begins_with("ALERT_READ#")
    ).get("Items", [])
    read_ids = {item["sk"].split("#", 1)[1] for item in read_items}
    items = [dict(alert, isRead=alert["id"] in read_ids) for alert in ALERTS]
    return _ok({"items": items})


def _read_alert(user_id, alert_id):
    alert = next((item for item in ALERTS if item["id"] == alert_id), None)
    if not alert:
        raise ValueError("Alert not found")
    table.put_item(
        Item={
            "pk": f"USER#{user_id}",
            "sk": f"ALERT_READ#{alert_id}",
            "readAt": _now(),
        }
    )
    return _ok(dict(alert, isRead=True))


def _get_tasks(user_id):
    items = table.query(
        KeyConditionExpression=Key("pk").eq(f"USER#{user_id}")
        & Key("sk").begins_with("TASK#")
    ).get("Items", [])
    tasks = [item["task"] for item in items]
    return _ok({"items": tasks or DEFAULT_TASKS})


def _put_task(user_id, task):
    task_id = str(task.get("id", "")).strip()
    if not task_id:
        raise ValueError("Task ID is required")
    table.put_item(
        Item={
            "pk": f"USER#{user_id}",
            "sk": f"TASK#{task_id}",
            "task": task,
            "updatedAt": task.get("updatedAt", _now()),
        }
    )
    return _ok(task)


def _register_device(user_id, body):
    token = str(body.get("token", "")).strip()
    if not token:
        raise ValueError("Device token is required")
    token_id = uuid.uuid5(uuid.NAMESPACE_URL, token).hex
    table.put_item(
        Item={
            "pk": f"USER#{user_id}",
            "sk": f"DEVICE#{token_id}",
            "token": token,
            "languageCode": body.get("languageCode", "kn"),
            "updatedAt": _now(),
        }
    )
    return _ok({"registered": True})


def _put_user_record(user_id, prefix, body):
    record_id = str(body.get("id") or uuid.uuid4())
    table.put_item(
        Item={
            "pk": f"USER#{user_id}",
            "sk": f"{prefix}#{record_id}",
            "payload": body,
            "createdAt": _now(),
        }
    )
    return _ok(body)


def _create_expert_case(user_id, expert_case):
    case_id = str(expert_case.get("id") or uuid.uuid4())
    expert_case["id"] = case_id
    expert_case["farmerId"] = user_id
    phone = str(expert_case.get("maskedPhone", ""))
    expert_case["maskedPhone"] = f"******{phone[-4:]}" if phone else "******"
    table.put_item(
        Item={
            "pk": "EXPERT_CASES",
            "sk": f"CASE#{case_id}",
            "case": expert_case,
            "updatedAt": _now(),
        }
    )
    table.put_item(
        Item={
            "pk": f"USER#{user_id}",
            "sk": f"CASE#{case_id}",
            "caseId": case_id,
            "updatedAt": _now(),
        }
    )
    return _ok(expert_case)


def _get_farmer_case(user_id, case_id):
    reference = table.get_item(
        Key={"pk": f"USER#{user_id}", "sk": f"CASE#{case_id}"}
    ).get("Item")
    if not reference:
        raise PermissionError()
    return _ok(_load_case(case_id))


def _expert_cases():
    items = table.query(
        KeyConditionExpression=Key("pk").eq("EXPERT_CASES")
        & Key("sk").begins_with("CASE#"),
        ScanIndexForward=False,
    ).get("Items", [])
    return _ok({"items": [item["case"] for item in items]})


def _load_case(case_id):
    item = table.get_item(
        Key={"pk": "EXPERT_CASES", "sk": f"CASE#{case_id}"}
    ).get("Item")
    if not item:
        raise ValueError("Case not found")
    return item["case"]


def _update_expert_case(case_id, body):
    expert_case = _load_case(case_id)
    expert_case["status"] = str(body.get("status", expert_case["status"]))
    expert_case["updatedAt"] = _now()
    table.put_item(
        Item={
            "pk": "EXPERT_CASES",
            "sk": f"CASE#{case_id}",
            "case": expert_case,
            "updatedAt": _now(),
        }
    )
    return _ok(expert_case)


def _add_expert_note(case_id, note):
    expert_case = _load_case(case_id)
    safe_note = {
        "id": str(note.get("id") or uuid.uuid4()),
        "author": str(note.get("author", "Expert"))[:80],
        "text": str(note.get("text", "")).strip()[:2000],
        "createdAt": note.get("createdAt", _now()),
    }
    if not safe_note["text"]:
        raise ValueError("Note is required")
    expert_case.setdefault("notes", []).append(safe_note)
    expert_case["updatedAt"] = _now()
    table.put_item(
        Item={
            "pk": "EXPERT_CASES",
            "sk": f"CASE#{case_id}",
            "case": expert_case,
            "updatedAt": _now(),
        }
    )
    return _ok(expert_case)


def _require_expert(claims):
    raw = claims.get("cognito:groups", "")
    groups = set(re.findall(r"[A-Za-z]+", raw))
    if not groups.intersection({"Expert", "Admin"}):
        raise PermissionError()


def _content_sync(user_id):
    alerts = json.loads(_get_alerts(user_id)["body"])["items"]
    tasks = json.loads(_get_tasks(user_id)["body"])["items"]
    return _ok(
        {
            "cursor": _now(),
            "alerts": alerts,
            "tasks": tasks,
            "marketQuotes": MARKET_QUOTES,
            "weather": WEATHER,
        }
    )


def _apply_for_scheme(user_id, body):
    scheme_id = str(body.get("schemeId", "")).strip()
    if not scheme_id:
        raise ValueError("Scheme ID is required")
    object_key = body.get("documentObjectKey")
    extracted_lines = []
    if object_key:
        _validate_object_key(user_id, object_key, "scheme-document")
        result = textract.detect_document_text(
            Document={"S3Object": {"Bucket": UPLOAD_BUCKET, "Name": object_key}}
        )
        extracted_lines = [
            block["Text"]
            for block in result.get("Blocks", [])
            if block.get("BlockType") == "LINE"
        ][:40]
    application_id = f"KM-{dt.datetime.now(dt.UTC):%Y%m%d}-{uuid.uuid4().hex[:8]}"
    table.put_item(
        Item={
            "pk": f"USER#{user_id}",
            "sk": f"APPLICATION#{application_id}",
            "applicationId": application_id,
            "schemeId": scheme_id,
            "documentObjectKey": object_key or "",
            "ocrLines": extracted_lines,
            "status": "documents_received",
            "createdAt": _now(),
        }
    )
    return _ok({"applicationId": application_id})


def _consume_ai_quota(user_id):
    today = dt.datetime.now(dt.UTC).date()
    expires = int(
        dt.datetime.combine(
            today + dt.timedelta(days=2), dt.time.min, tzinfo=dt.UTC
        ).timestamp()
    )
    table.update_item(
        Key={"pk": f"USER#{user_id}", "sk": f"QUOTA#{today.isoformat()}"},
        UpdateExpression="SET expiresAt = :expires ADD aiCalls :one",
        ConditionExpression=(
            "attribute_not_exists(aiCalls) OR aiCalls < :dailyLimit"
        ),
        ExpressionAttributeValues={
            ":expires": expires,
            ":one": 1,
            ":dailyLimit": AI_DAILY_QUOTA,
        },
    )


def _invoke_bedrock(content, max_tokens):
    payload = {
        "anthropic_version": "bedrock-2023-05-31",
        "max_tokens": max_tokens,
        "temperature": 0.1,
        "messages": [{"role": "user", "content": content}],
    }
    arguments = {
        "modelId": BEDROCK_MODEL_ID,
        "contentType": "application/json",
        "accept": "application/json",
        "body": json.dumps(payload),
    }
    if BEDROCK_GUARDRAIL_ID:
        arguments["guardrailIdentifier"] = BEDROCK_GUARDRAIL_ID
        arguments["guardrailVersion"] = BEDROCK_GUARDRAIL_VERSION
    result = bedrock.invoke_model(**arguments)
    decoded = json.loads(result["body"].read())
    return decoded["content"][0]["text"].strip()


def _extract_json(text):
    match = re.search(r"\{.*\}", text, re.DOTALL)
    if not match:
        raise ValueError("AI response was not valid JSON")
    return json.loads(match.group(0))


def _now():
    return dt.datetime.now(dt.UTC).isoformat().replace("+00:00", "Z")


def _ok(body):
    return _response(200, body)


def _response(status_code, body):
    return {
        "statusCode": status_code,
        "headers": {
            "Content-Type": "application/json",
            "Cache-Control": "no-store",
        },
        "body": json.dumps(body, separators=(",", ":"), ensure_ascii=False),
    }
