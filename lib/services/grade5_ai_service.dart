import 'dart:convert';
import 'package:http/http.dart' as http;
import 'grade5_license_service.dart';

class Grade5AiService {
  static const functionUrl = 'https://phspkksiwjkxxmpgzvbu.supabase.co/functions/v1/grade5-ai';

  Future<Map<String, dynamic>> _post(Map<String, dynamic> payload) async {
    final identity = await Grade5LicenseService().identity();
    final response = await http.post(
      Uri.parse(functionUrl),
      headers: {'Content-Type': 'application/json', 'apikey': Grade5LicenseService.publishableKey},
      body: jsonEncode({
        ...payload, 'project_code': Grade5LicenseService.projectCode, ...identity,
      }),
    ).timeout(const Duration(seconds: 70));
    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) {
      if (response.statusCode >= 400 || decoded['ok'] == false) {
        throw Exception(decoded['message'] ?? 'AI සේවාවෙන් පිළිතුරක් ලබාගත නොහැකි විය.');
      }
      return decoded;
    }
    throw Exception('AI සේවාවෙන් වැරදි ප්‍රතිචාරයක් ලැබුණි.');
  }

  Future<Map<String, dynamic>> generateQuestion({
    required String subject, required String topic, required String difficulty, required String model,
  }) => _post({'action': 'generate_question', 'subject': subject, 'topic': topic,
    'difficulty': difficulty, 'model': model});

  Future<Map<String, dynamic>> teachLesson({
    required String subject,
    required String lessonTitle,
    required Map<String, dynamic> lessonContext,
    required String learnerQuestion,
  }) => _post({
    'action': 'teach_lesson',
    'subject': subject,
    'lesson_title': lessonTitle,
    'lesson_context': lessonContext,
    'learner_question': learnerQuestion,
    'model': 'gemini-3.5-flash-lite',
  });

  Future<Map<String, dynamic>> explainAnswer({
    required String question, required String studentAnswer, required String model,
  }) => _post({'action': 'explain_answer', 'question': question,
    'student_answer': studentAnswer, 'model': model});
}
