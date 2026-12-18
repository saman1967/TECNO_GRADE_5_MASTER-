# TECNO GRADE 5 MASTER

Sinhala-first Grade 5 scholarship learning app for Android and Windows.

## Current status
Phase 01 starter interface only. This is not the completed education product. Syllabus content, question papers, verified answers, full offline database, Groq AI backend, school/parent accounts and TECNO commercial licensing are not yet implemented.

## Build locally
Install Flutter stable and Android Studio, then:
```bash
flutter pub get
flutter create --platforms=android,windows --org lk.tecno .
flutter build apk --release
```

## GitHub Actions
Push to main to build a test APK artifact. Push a version tag such as `v0.1.0` to build and publish a GitHub Release APK.

## Secrets
Never commit Groq keys, Supabase service-role keys, signing keys, or TECNO license secrets. Groq must be called through a protected server-side function. Commercial licensing must use the approved TECNO Universal License service.
