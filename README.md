# KrishiMandal Karnataka Pilot

Kannada-first, voice-led Flutter rebuild of KrishiMandal for a 50-100 farmer
pilot in Karnataka.

- Flutter `3.44.0` stable, Dart `3.12.0`
- Android API `24-36`
- Demo package: `in.krishimandal.krishimandal.demo`
- Production package: `in.krishimandal.krishimandal`
- Farmer app: Flutter Android
- Expert console: Flutter web
- Pilot districts: Bengaluru Rural, Mysuru, Belagavi
- Pilot crops: ragi, paddy, maize, tomato, sugarcane
- Pilot languages: Kannada, English, Hindi
- Marathi files remain in the repo but are hidden from the pilot selector

The demo flavor is fully usable with bundled Karnataka sample data and creates
no AWS, Sarvam, FCM, Bedrock, Textract, or S3 charges.

## Implemented

- Copilot-first home screen with hold-to-talk, typed fallback, suggested
  questions, alert preview, farm summary, and recent conversations
- Farm-aware copilot responses with confidence, citations, timestamps,
  suggested follow-ups, action cards, thumbs-up/down feedback, and expert
  escalation
- Demo Sarvam-style STT/TTS flow, with production calls kept server-side
- SQLite cache for copilot responses, alerts, tasks, and an idempotent outbox
- Offline, queued, syncing, stale-data, permission-denied, and retry states
- Alert inbox for weather, market, task, and expert updates
- Smart task planner with copilot-created reminders and offline sync
- Karnataka mandi net-return comparison by distance and transport estimate
- Diagnosis safety warnings, image-quality display, and expert escalation
- Offline-marked Kannada learning content
- Firebase device registration scaffold for localized push notifications
- Flutter web expert console with case queue, masked contact, status updates,
  notes, and audit trail
- AWS SAM backend with Cognito, API Gateway, Lambda, DynamoDB, S3, Textract,
  Bedrock, Sarvam STT/TTS, EventBridge schedule, quotas, throttling, and budget
  controls

## First-Time Flutter Setup

Flutter is installed at `C:\src\flutter`. Keep it out of OneDrive and
`Program Files`.

1. Add `C:\src\flutter\bin` to your user `PATH`.
2. Restart PowerShell, VS Code, and Android Studio.
3. In Android Studio, install the Flutter plugin.
4. Install Android SDK Platform 36, Platform-Tools, Build-Tools, Command-line
   Tools, and Emulator.
5. Accept Android licenses.

```powershell
flutter --version
flutter doctor -v
flutter doctor --android-licenses
flutter devices
```

## Run On Emulator

Start the Pixel emulator from Android Studio Device Manager, or:

```powershell
& "$env:LOCALAPPDATA\Android\Sdk\emulator\emulator.exe" -avd KrishiMandal_API_36
```

Then run:

```powershell
flutter pub get
flutter run --flavor demo -t lib/main_demo.dart
```

Demo login:

1. Select Kannada, English, or Hindi.
2. Enter any valid 10-digit Indian mobile number.
3. Enter OTP `123456`.
4. Finish onboarding and consent.

## Install On Your Android Phone

Enable USB debugging:

1. On the phone, open Settings > About phone.
2. Tap Build number 7 times to enable Developer options.
3. Open Developer options and enable USB debugging.
4. Connect the phone by USB and accept the RSA prompt.

Check the phone is connected:

```powershell
adb devices
```

Install the already built demo APK:

```powershell
adb install -r dist\KrishiMandal-karnataka-demo-1.1.0.apk
```

Or run directly from Flutter:

```powershell
flutter devices
flutter run --flavor demo -t lib/main_demo.dart -d <device-id>
```

Reset the demo app on the phone:

```powershell
adb shell pm clear in.krishimandal.krishimandal.demo
```

## Expert Console

Build output is in `build\web`, and a zip is packaged at:

```text
dist/KrishiMandal-expert-console-web-1.1.0.zip
```

Run the demo expert console locally:

```powershell
flutter run -d chrome -t lib/main_expert.dart --dart-define=DEMO_EXPERT=true
```

Demo expert login also uses OTP `123456`.

## Production Configuration

Copy `config/production.example.json` to ignored `config/production.json` and
replace the public production values:

- `API_BASE_URL`
- Cognito `PoolId`
- Cognito `AppClientId`
- AWS `Region`
- Firebase project/app/messaging public IDs

Never put AWS access keys, Sarvam keys, FCM server credentials, Twilio secrets,
or private model credentials in Flutter. Those stay in Lambda/SAM parameters.

Run production Android:

```powershell
flutter run `
  --flavor production `
  -t lib/main_production.dart `
  --dart-define-from-file=config/production.json
```

Build production AAB:

```powershell
flutter build appbundle `
  --release `
  --flavor production `
  -t lib/main_production.dart `
  --dart-define-from-file=config/production.json
```

## Backend Deploy

Install AWS CLI and AWS SAM CLI, configure AWS, then:

```powershell
cd backend
sam build --template-file template.yaml
sam deploy --guided --capabilities CAPABILITY_IAM
```

Recommended guided parameters:

```text
Stack Name: krishimandal-karnataka-pilot
Region: ap-south-1
BudgetEmail: your-email@example.com
MonthlyBudgetAmount: 25
AiDailyQuota: 10
BedrockModelId: enabled Bedrock model or inference profile ID
BedrockGuardrailId: deployed agriculture guardrail ID
SarvamApiKey: your Sarvam server-side key
```

The backend exposes:

```text
POST  /v1/copilot/messages
POST  /v1/speech/transcriptions
POST  /v1/speech/synthesis
GET   /v1/alerts
PATCH /v1/alerts/{id}
GET   /v1/tasks
POST  /v1/tasks
PATCH /v1/tasks/{id}
POST  /v1/devices
POST  /v1/feedback
POST  /v1/expert-cases
GET   /v1/expert-cases/{id}
GET   /v1/content/sync
GET   /v1/expert/cases
PATCH /v1/expert/cases/{id}
POST  /v1/expert/cases/{id}/notes
```

The older `POST /v1/assistant/messages` endpoint remains as a temporary alias.

## Verification

```powershell
flutter analyze
flutter test
python -m py_compile backend\src\app.py backend\src\sync.py backend\src\auto_confirm.py
```

Current checks pass. The only localization warning is for Marathi pilot strings;
that locale is intentionally hidden for the Karnataka pilot while the old file
is retained.

## Release Artifacts

```text
dist/KrishiMandal-karnataka-demo-1.1.0.apk
dist/KrishiMandal-karnataka-production-1.1.0.aab
dist/KrishiMandal-expert-console-web-1.1.0.zip
dist/SHA256SUMS.txt
```

Latest checksums are stored in `dist/SHA256SUMS.txt`.
