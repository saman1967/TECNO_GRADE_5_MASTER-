# TECNO GRADE 5 MASTER

Sinhala-medium offline-first practice app focused only on the Sri Lankan Grade 5 Scholarship Examination.

## Implemented in this phase
- Paper I reasoning, number-pattern and logic practice
- Paper II Sinhala, Mathematics and Environment-related practice
- Offline MCQs with answer explanations
- Timed mixed mock-practice mode
- Local XP and completed-practice tracking
- 365-day repeating weekly study-plan framework
- Shared Flutter codebase for Windows and Android

## Content status
Bundled questions are original sample practice items, not official past papers or a complete syllabus transcription. The current Grade 5 NIE syllabus, teacher-guide outcomes, complete term-by-term lessons, reviewed question bank and official examination blueprint still require source verification and teacher review before being labelled complete.

## Build
```bash
flutter pub get
flutter test
flutter build apk --release
flutter build windows --release
```
GitHub Actions builds Android and Windows release artifacts on pushes to main and version tags.

## Security
Never commit API keys, Supabase service-role keys, signing keys or TECNO license secrets.