# TECNO GRADE 5 MASTER

Sinhala-first learning app for the Sri Lankan Grade 5 Scholarship Examination only.

## Features
- Paper I and Paper II practice with local sample questions.
- Timed mock examination and local progress points.
- AI question generation and answer explanation through a secured Supabase Edge Function.
- Settings for Gemini model selection.
- Mandatory TECNO Universal License V2 startup gate: unlicensed, pending, rejected, suspended, and expired installations cannot enter the dashboard.
- Client activation requests are submitted to the existing Central License V2 project; dashboard access is granted only after the server confirms an ACTIVE license.
- Release builds for Android APK and Windows Release package.

## Secure AI configuration
The Gemini API key is never placed in Flutter source, GitHub, APK, or EXE.

In the existing tecno-central-license Supabase project, configure the Edge Function secret:
- GEMINI_API_KEY = Gemini API key from Google AI Studio.

The grade5-ai Edge Function checks the device's TECNO Universal License V2 activation and active license before calling Gemini. It uses the existing central license database; no new Supabase project or license database is created.

## Build
```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
flutter build windows --release
```

The GitHub Actions workflows build the Android Release APK and Windows Release package.

## Content status
The offline questions are starter examples, not a complete official examination question bank. AI-generated questions should be reviewed by a qualified teacher before being treated as official exam content. The 365-day planner currently repeats a weekly learning pattern.
