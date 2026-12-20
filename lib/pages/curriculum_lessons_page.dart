import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/grade5_ai_service.dart';

class CurriculumLessonsPage extends StatefulWidget {
  const CurriculumLessonsPage({super.key});
  @override
  State<CurriculumLessonsPage> createState() => _CurriculumLessonsPageState();
}
class _CurriculumLessonsPageState extends State<CurriculumLessonsPage> {
  late Future<Map<String, dynamic>> _catalog;
  @override
  void initState() { super.initState(); _catalog = _loadCatalog(); }
  Future<Map<String, dynamic>> _loadCatalog() async {
    final raw = await rootBundle.loadString('assets/content/grade5_lessons_si_term1.json');
    return jsonDecode(raw) as Map<String, dynamic>;
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('විෂය නිර්දේශය අනුව පාඩම්')),
    body: FutureBuilder<Map<String, dynamic>>(
      future: _catalog,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
        if (snapshot.hasError || !snapshot.hasData) return const Center(child: Text('පාඩම් ලැයිස්තුව ලබාගැනීමට නොහැකි විය.'));
        final subjects = snapshot.data!['subjects'] as List<dynamic>? ?? [];
        return ListView(padding: const EdgeInsets.all(16), children: [
          Card(color: Colors.blue.shade50, child: const Padding(
            padding: EdgeInsets.all(14),
            child: Text('දරුවාට කැමති විෂය තෝරන්න. පාඩමක් විවෘත කර පැහැදිලි කිරීම, උදාහරණ, පුහුණුව සහ AI ගුරුවරයා භාවිත කරන්න.', style: TextStyle(fontSize: 15)))),
          ...subjects.map((rawSubject) {
            final subject = rawSubject as Map<String, dynamic>;
            final lessons = subject['lessons'] as List<dynamic>? ?? [];
            return Card(child: ExpansionTile(
              leading: const Icon(Icons.menu_book, color: Color(0xFF1769AA)),
              title: Text(subject['title']?.toString() ?? 'විෂය', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(lessons.isEmpty ? 'පාඩම් අන්තර්ගතය තවම සකස් කරමින් පවතී' : 'පාඩම් ' + lessons.length.toString() + 'ක්'),
              children: lessons.map((rawLesson) {
                final lesson = rawLesson as Map<String, dynamic>;
                return ListTile(
                  title: Text(lesson['title']?.toString() ?? 'පාඩම'),
                  subtitle: Text(lesson['summary']?.toString() ?? ''),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LessonDetailPage(subject: subject, lesson: lesson))),
                );
              }).toList(),
            ));
          }),
          const Padding(padding: EdgeInsets.all(8), child: Text(
            'සටහන: මෙහි දැනට ඇතුළත් වන්නේ ආරම්භක පාඩම් කිහිපයක් පමණි. සම්පූර්ණ නිල පාඩම් අනුපිළිවෙළ NIE ගුරු මාර්ගෝපදේශ සමඟ තහවුරු කරමින් එකතු කළ යුතුය.',
            style: TextStyle(fontSize: 12, color: Colors.black54))),
        ]);
      },
    ),
  );
}

class LessonDetailPage extends StatefulWidget {
  final Map<String, dynamic> subject;
  final Map<String, dynamic> lesson;
  const LessonDetailPage({super.key, required this.subject, required this.lesson});
  @override
  State<LessonDetailPage> createState() => _LessonDetailPageState();
}
class _LessonDetailPageState extends State<LessonDetailPage> {
  bool _busy = false;
  Map<String, dynamic>? _aiLesson;
  String? _error;
  final _question = TextEditingController();
  @override
  void dispose() { _question.dispose(); super.dispose(); }

  List<String> _strings(dynamic value) => value is List ? value.map((e) => e.toString()).toList() : [];
  Widget _section(String title, dynamic value) {
    final values = _strings(value);
    if (values.isEmpty && (value == null || value.toString().trim().isEmpty)) return const SizedBox.shrink();
    return Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (values.isNotEmpty) ...values.map((line) => Padding(
          padding: const EdgeInsets.only(bottom: 7), child: Text('• ' + line, style: const TextStyle(fontSize: 15, height: 1.4))))
        else Text(value.toString(), style: const TextStyle(fontSize: 15, height: 1.4)),
      ])));
  }

  Future<void> _askTeacher() async {
    setState(() { _busy = true; _error = null; _aiLesson = null; });
    try {
      final plan = widget.lesson['lesson_plan'] as Map<String, dynamic>? ?? {};
      final context = <String, dynamic>{
        'summary': widget.lesson['summary'] ?? '',
        'content': widget.lesson['content'] ?? [],
        'activity': widget.lesson['activity'] ?? '',
        'objectives': plan['objectives'] ?? [],
        'teacher_explanation': plan['teacher_explanation'] ?? [],
        'worked_example': plan['worked_example'] ?? '',
        'guided_practice': plan['guided_practice'] ?? [],
        'independent_practice': plan['independent_practice'] ?? [],
        'remedial_support': plan['remedial_support'] ?? '',
      };
      final response = await Grade5AiService().teachLesson(
        subject: widget.subject['title']?.toString() ?? '',
        lessonTitle: widget.lesson['title']?.toString() ?? '',
        lessonContext: context,
        learnerQuestion: _question.text.trim(),
      );
      if (mounted) setState(() => _aiLesson = response['result'] is Map<String, dynamic> ? response['result'] as Map<String, dynamic> : response);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally { if (mounted) setState(() => _busy = false); }
  }

  @override
  Widget build(BuildContext context) {
    final plan = widget.lesson['lesson_plan'] as Map<String, dynamic>? ?? {};
    final questions = widget.lesson['questions'] as List<dynamic>? ?? [];
    return Scaffold(
      appBar: AppBar(title: Text(widget.lesson['title']?.toString() ?? 'පාඩම')),
      body: ListView(padding: const EdgeInsets.all(14), children: [
        Text(widget.subject['title']?.toString() ?? '', style: const TextStyle(color: Color(0xFF1769AA), fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Text(widget.lesson['summary']?.toString() ?? '', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        _section('අද අපි ඉගෙනගන්නේ', plan['objectives']),
        _section('පෙර දැනුම මතක් කරගනිමු', plan['prior_knowledge']),
        _section('පාඩම සරලව', plan['teacher_explanation'] ?? widget.lesson['content']),
        _section('උදාහරණයක් බලමු', plan['worked_example'] ?? widget.lesson['activity']),
        _section('එකට පුහුණු වෙමු', plan['guided_practice']),
        _section('දැන් ඔයාම කරලා බලන්න', plan['independent_practice']),
        _section('නැවත මතක් කරගන්න', plan['remedial_support']),
        if (questions.isNotEmpty) ...[
          const Padding(padding: EdgeInsets.fromLTRB(4, 12, 4, 4), child: Text('පාඩම අවසානයේ පුහුණු ප්‍රශ්න', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
          ...questions.take(5).toList().asMap().entries.map((entry) {
            final q = entry.value as Map<String, dynamic>;
            final options = q['options'] as List<dynamic>? ?? [];
            final answer = q['answer'] is int ? q['answer'] as int : -1;
            return Card(child: Padding(padding: const EdgeInsets.all(12), child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text((entry.key + 1).toString() + '. ' + (q['q'] ?? '').toString(), style: const TextStyle(fontWeight: FontWeight.bold)),
                ...options.asMap().entries.map((option) => Text(String.fromCharCode(65 + option.key) + '. ' + option.value.toString())),
                if (answer >= 0 && answer < options.length) Text('පිළිතුර: ' + options[answer].toString(), style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w600)),
                if (q['why'] != null) Text(q['why'].toString()),
              ])));
          }),
        ],
        const SizedBox(height: 18),
        const Text('AI ගුරුවරයාගෙන් මේ පාඩම තව ඉගෙනගන්න', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        TextField(controller: _question, maxLines: 2, decoration: const InputDecoration(
          hintText: 'තේරුණේ නැති තැනක් තිබේ නම් මෙතැන ලියන්න (අනිවාර්ය නැහැ)', border: OutlineInputBorder())),
        const SizedBox(height: 8),
        FilledButton.icon(onPressed: _busy ? null : _askTeacher, icon: const Icon(Icons.auto_awesome),
          label: Text(_busy ? 'AI ගුරුවරයා උගන්වමින්...' : 'මට මේ පාඩම උගන්වන්න')),
        if (_error != null) Padding(padding: const EdgeInsets.all(8), child: Text(_error!, style: const TextStyle(color: Colors.red))),
        if (_aiLesson != null) ...[
          _section('AI පැහැදිලි කිරීම', _aiLesson!['simple_explanation']),
          _section('තවත් උදාහරණ', _aiLesson!['examples']),
          _section('දැන් පිළිතුරු දෙන්න', _aiLesson!['check_question']),
          _section('පිළිතුර සහ හේතුව', _aiLesson!['answer_explanation']),
          _section('දිරිගැන්වීම', _aiLesson!['encouragement']),
        ],
      ]),
    );
  }
}
