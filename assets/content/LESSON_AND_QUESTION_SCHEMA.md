# TECNO GRADE 5 MASTER – Offline Content Schema

This folder is the source of truth for offline Grade 5 learning content.

## Lesson record

Each lesson should contain:
- `id`: stable unique ID
- `subject_id`: catalog subject ID
- `term`: 1, 2 or 3 when verified
- `unit_title_si` and `lesson_title_si`
- `learning_outcomes`: verified outcomes, in Sinhala
- `explanation_si`: original child-friendly explanation
- `examples`: original examples
- `activities`: guided activities
- `source`: official source title, URL and page/reference
- `review_status`: draft, verified or approved

## Question record

Each question should contain:
- `id`, `lesson_id`, `subject_id`
- `type`: mcq, true_false, short_answer or structured
- `prompt_si`
- `options` for MCQ
- `correct_answer`
- `explanation_si`
- `difficulty`: easy, medium or challenging
- `marks`
- `source` and `review_status`

## Content quality gates

1. Verify scope and learning outcomes against the current NIE Grade 5 syllabus/teacher guide.
2. Do not invent lesson titles, textbook pages or official outcomes.
3. Questions and explanations must be original and age-appropriate.
4. Every answer must be checked before being marked approved.
5. Keep all approved lesson and practice content available offline.
6. AI-generated content must never be silently added to the approved question bank.

## Current status

The catalog is a foundation only. It is not a completed syllabus or a populated lesson database.
