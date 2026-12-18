import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'services/lesson_paper_service.dart';
import 'services/learning_progress.dart';

const Color navy = Color(0xFF102A56);
const Color blue = Color(0xFF1769AA);

void main() => runApp(const TecnoGrade5App());

class TecnoGrade5App extends StatelessWidget {
  const TecnoGrade5App({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'TECNO GRADE 5 MASTER',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: blue),
      scaffoldBackgroundColor: const Color(0xFFF7F9FC), appBarTheme: const AppBarTheme(backgroundColor: navy, foregroundColor: Colors.white)),
    home: const StudentDashboard(),
  );
}

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});
  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  late Future<Map<String, dynamic>> _content;
  @override
  void initState() { super.initState(); _content = _loadContent(); }

  Future<Map<String, dynamic>> _loadContent() async {
    final raw = await rootBundle.loadString('assets/content/grade5_lessons_si_term1.json');
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(backgroundColor: navy, foregroundColor: Colors.white,
      title: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('TECNO GRADE 5 MASTER', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        Text('SMART SCHOLARSHIP LEARNING SYSTEM', style: TextStyle(fontSize: 10)),
      ])),
    body: FutureBuilder<Map<String, dynamic>>(
      future: _content,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
        if (snapshot.hasError || !snapshot.hasData) return Center(child: Text('පාඩම් දත්ත විවෘත කළ නොහැක: ${snapshot.error}'));
        final subjects = (snapshot.data!['subjects'] as List).cast<Map<String, dynamic>>();
        const subjectOrder = ['general-ability','sinhala','mathematics','environment','elementary-science','english','second-language','religion','integrated-aesthetics','health-physical-education','co-curricular'];
        subjects.sort((a,b) => subjectOrder.indexOf(a['id']).compareTo(subjectOrder.indexOf(b['id'])));
        return LayoutBuilder(builder: (context, constraints) {
          final columns = constraints.maxWidth > 850 ? 3 : constraints.maxWidth > 560 ? 2 : 1;
          return SingleChildScrollView(padding: const EdgeInsets.all(18), child: Align(alignment: Alignment.topLeft, child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1100), child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(width: double.infinity, padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(gradient: const LinearGradient(colors: [navy, blue]), borderRadius: BorderRadius.circular(22)),
                  child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('ආයුබෝවන්! 👋', style: TextStyle(color: Colors.white70)),
                    SizedBox(height: 8),
                    Text('ශිෂ්‍යත්වයට අදත් සූදානම් වෙමු!', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    SizedBox(height: 8), Text('ඔබේ දැනුම දිනෙන් දින වැඩි කරගන්න.', style: TextStyle(color: Colors.white)),
                  ])),
                const SizedBox(height: 14),
                const LearningJourneyCard(),
                const SizedBox(height: 18),
                Wrap(spacing: 12, runSpacing: 12, children: [
                  SizedBox(width: 260, child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: blue, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 18)),
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DigitalTeacherPage(subjects: subjects))),
                    icon: const Icon(Icons.smart_toy), label: const Text('AI / DIGITAL TEACHER'),
                  )),
                  SizedBox(width: 260, child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: navy, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 18)),
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GlobalPaperSelectPage(subjects: subjects))),
                    icon: const Icon(Icons.description), label: const Text('QUESTION PAPER GENERATOR'),
                  )),
                ]),
                const SizedBox(height: 22),
                const Text('විෂය අනුව පාඩම්', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: navy)),
                const SizedBox(height: 5),
                const Text('සියලු ඉගෙනුම් අංශ • Offline පාඩම්', style: TextStyle(color: Colors.black54)),
                const SizedBox(height: 12),
                GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                  itemCount: subjects.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: columns,
                    crossAxisSpacing: 12, mainAxisSpacing: 12, mainAxisExtent: 118),
                  itemBuilder: (context, index) {
                    final subject = subjects[index];
                    final lessons = (subject['lessons'] as List);
                    final ready = lessons.isNotEmpty;
                    return Card(color: navy, child: InkWell(borderRadius: BorderRadius.circular(16),
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => subject['id'] == 'religion' ? ReligionTracksPage(tracks: (snapshot.data!['religion_tracks'] as List).cast<Map<String, dynamic>>()) : SubjectPage(subject: subject))),
                      child: Padding(padding: const EdgeInsets.all(14), child: Row(children: [
                        Icon(_subjectIcon(subject['id'] as String), color: Colors.white, size: 30),
                        const SizedBox(width: 12),
                        Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(subject['title'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
                          const SizedBox(height: 5),
                          Text(ready ? '${lessons.length} පාඩම් සූදානම්' : 'පාඩම් දත්ත සකස් වෙමින් පවතී',
                            style: const TextStyle(fontSize: 11, color: Colors.white70)),
                        ])),
                        const Icon(Icons.chevron_right, color: Colors.white),
                      ]))));
                  }),
                const SizedBox(height: 18),
                const Text('දත්ත සටහන: සියලු ඉගෙනුම් අංශ ලැයිස්තුගත කර ඇත. පාඩම් අන්තර්ගතය NIE ගුරු මාර්ගෝපදේශ අනුව තහවුරු කරමින් එකතු කෙරේ.',
                  style: TextStyle(fontSize: 12, color: Colors.black54)),
              ]))));
        });
      }),
  );

  IconData _subjectIcon(String id) => switch (id) {
    'sinhala' => Icons.menu_book_rounded,
    'mathematics' => Icons.calculate_rounded,
    'environment' => Icons.eco_rounded,
    'english' => Icons.language_rounded,
    'religion' => Icons.volunteer_activism_rounded,
    'integrated-aesthetics' => Icons.palette_rounded,
    'health-physical-education' => Icons.sports_soccer_rounded,
    'co-curricular' => Icons.groups_rounded,
    'elementary-science' => Icons.science_rounded,
    _ => Icons.translate_rounded,
  };
}

class LearningJourneyCard extends StatelessWidget {
  const LearningJourneyCard({super.key});
  @override
  Widget build(BuildContext context) => FutureBuilder<List<dynamic>>(
    future: Future.wait([LearningProgress.completedLessons(), LearningProgress.totalXp(), LearningProgress.streak()]),
    builder: (context, snapshot) {
      final done = snapshot.data == null ? <String>{} : snapshot.data![0] as Set<String>;
      final xp = snapshot.data == null ? 0 : snapshot.data![1] as int;
      final streak = snapshot.data == null ? 0 : snapshot.data![2] as int;
      final level = xp ~/ 100 + 1;
      return Card(elevation: 2, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const CircleAvatar(radius: 23, backgroundColor: Color(0xFFFFF1C7), child: Icon(Icons.emoji_events, color: Color(0xFFB77900), size: 28)),
            const SizedBox(width: 12),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('මගේ ඉගෙනුම් ගමන', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: navy)),
              Text('පුංචි පියවරකින් විශාල ජයග්‍රහණයක්!', style: TextStyle(color: Colors.black54, fontSize: 12)),
            ])),
            Text('LEVEL $level', style: const TextStyle(color: blue, fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: _JourneyStat(icon: Icons.stars_rounded, value: '$xp XP', label: 'ලකුණු')),
            Expanded(child: _JourneyStat(icon: Icons.menu_book_rounded, value: '${done.length}', label: 'අවසන් කළ පාඩම්')),
            Expanded(child: _JourneyStat(icon: Icons.local_fire_department_rounded, value: '$streak', label: 'දින අඛණ්ඩව')),
          ]),
          const SizedBox(height: 12),
          ClipRRect(borderRadius: BorderRadius.circular(10), child: LinearProgressIndicator(value: (xp % 100) / 100, minHeight: 9, backgroundColor: const Color(0xFFE8EEF6), color: const Color(0xFFFFB300))),
          const SizedBox(height: 5),
          Text('${100 - (xp % 100)} XP තව එකතු කර ඊළඟ Level එකට යමු!', style: const TextStyle(fontSize: 11, color: Colors.black54)),
        ])));
    },
  );
}
class _JourneyStat extends StatelessWidget {
  final IconData icon; final String value; final String label;
  const _JourneyStat({required this.icon, required this.value, required this.label});
  @override
  Widget build(BuildContext context) => Column(children: [
    Icon(icon, color: blue, size: 22), const SizedBox(height: 3),
    Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: navy)),
    Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: Colors.black54)),
  ]);
}

class DigitalTeacherPage extends StatelessWidget {
  final List<Map<String, dynamic>> subjects;
  const DigitalTeacherPage({super.key, required this.subjects});

  @override
  Widget build(BuildContext context) {
    final lessons = <Map<String, dynamic>>[];
    for (final subject in subjects) {
      for (final lesson in (subject['lessons'] as List? ?? const [])) {
        lessons.add({...lesson as Map<String, dynamic>, '_subject': subject['title']});
      }
    }
    return Scaffold(
      appBar: AppBar(backgroundColor: navy, foregroundColor: Colors.white, title: const Text('Digital Teacher')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(color: const Color(0xFFEAF3FC), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          Text('ගුරුවරයෙකු සමඟ පියවරෙන් පියවර ඉගෙනගනිමු', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: navy)),
          SizedBox(height: 8),
          Text('පාඩමක් තෝරන්න. ඉගෙනුම් අරමුණු, පෙර දැනුම, ගුරු පැහැදිලි කිරීම, උදාහරණ, පුහුණුව සහ නැවත ඉගැන්වීමේ කොටස් සමඟ ඉගෙනගන්න. මෙය දැනට Offline Digital Teacher ආකාරයයි; සජීවී AI සංවාදය තවම සම්බන්ධ කර නැත.'),
        ]))),
        const SizedBox(height: 10),
        ...lessons.map((lesson) => Card(child: ListTile(
          leading: const Icon(Icons.school, color: blue),
          title: Text(lesson['title'] as String),
          subtitle: Text(lesson['_subject'] as String),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LessonPage(lesson: lesson))),
        ))),
      ]),
    );
  }
}

class GlobalPaperSelectPage extends StatelessWidget {
  final List<Map<String, dynamic>> subjects;
  const GlobalPaperSelectPage({super.key, required this.subjects});

  @override
  Widget build(BuildContext context) {
    final lessons = <Map<String, dynamic>>[];
    for (final subject in subjects) {
      for (final lesson in (subject['lessons'] as List? ?? const [])) {
        lessons.add({...lesson as Map<String, dynamic>, '_subject': subject['title']});
      }
    }
    return Scaffold(
      appBar: AppBar(backgroundColor: navy, foregroundColor: Colors.white, title: const Text('Question Paper Generator')),
      body: lessons.isEmpty ? const Center(child: Text('ප්‍රශ්න සහිත පාඩම් තවම නැත.')) : ListView.separated(
        padding: const EdgeInsets.all(16), itemCount: lessons.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, i) {
          final lesson = lessons[i];
          final count = (lesson['questions'] as List? ?? const []).length;
          return Card(child: ListTile(
            leading: const Icon(Icons.description, color: blue),
            title: Text(lesson['title'] as String),
            subtitle: Text("${lesson['_subject']} • ප්‍රශ්න $count"),
            trailing: const Icon(Icons.chevron_right),
            onTap: count == 0 ? null : () => Navigator.push(context, MaterialPageRoute(builder: (_) => PaperGeneratorPage(lesson: lesson))),
          ));
        },
      ),
    );
  }
}

class SubjectPage extends StatelessWidget {
  final Map<String, dynamic> subject;
  const SubjectPage({super.key, required this.subject});
  @override
  Widget build(BuildContext context) {
    final lessons = (subject['lessons'] as List).cast<Map<String, dynamic>>();
    return Scaffold(
      appBar: AppBar(backgroundColor: navy, foregroundColor: Colors.white, title: Text(subject['title'] as String)),
      body: lessons.isEmpty
        ? const Center(child: Padding(padding: EdgeInsets.all(24), child: Text('මෙම විෂයට අදාළ නිල පාඩම් දත්ත තවම එකතු කර නැත. ඊළඟ යාවත්කාලීනයකදී එකතු කෙරේ.', textAlign: TextAlign.center)))
        : ListView.separated(padding: const EdgeInsets.all(16), itemCount: lessons.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final lesson = lessons[index];
            return Card(child: ListTile(leading: CircleAvatar(backgroundColor: const Color(0xFFE6F0FA), child: Text('${index + 1}', style: const TextStyle(color: navy))),
              title: Text(lesson['title'] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(lesson['summary'] as String),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LessonPage(lesson: lesson)))));
          }),
    );
  }
}

class ReligionTracksPage extends StatelessWidget {
  final List<Map<String, dynamic>> tracks;
  const ReligionTracksPage({super.key, required this.tracks});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(backgroundColor: navy, foregroundColor: Colors.white, title: const Text('ආගම හා සාරධර්ම')),
    body: ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: tracks.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final track = tracks[index];
        return Card(child: ListTile(
          leading: const Icon(Icons.volunteer_activism, color: blue),
          title: Text(track['title'] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: const Text('වෙනම ඉගෙනුම් අංශය'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReligionTrackPage(track: track))),
        ));
      },
    ),
  );
}

class ReligionTrackPage extends StatelessWidget {
  final Map<String, dynamic> track;
  const ReligionTrackPage({super.key, required this.track});

  @override
  Widget build(BuildContext context) {
    final lessons = (track['lessons'] as List?) ?? const [];
    return Scaffold(
      appBar: AppBar(backgroundColor: navy, foregroundColor: Colors.white, title: Text(track['title'] as String)),
      body: lessons.isEmpty
        ? const Center(child: Padding(
            padding: EdgeInsets.all(24),
            child: Text('මෙම ආගම සඳහා නිල 5 ශ්‍රේණි විෂය නිර්දේශය තහවුරු කර පාඩම් ඇතුළත් කරමින් පවතී. සියලු ආගම් සඳහා වෙන වෙනම පාඩම් ලබාදෙනු ඇත.', textAlign: TextAlign.center),
          ))
        : const Center(child: Text('පාඩම් සූදානම්')),
    );
  }
}

Widget _teachingSection(String heading, dynamic values) {
  final items = (values as List? ?? const []).cast<String>();
  return Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(heading, style: const TextStyle(fontWeight: FontWeight.bold, color: navy)),
    const SizedBox(height: 8),
    ...items.asMap().entries.map((e) => Padding(padding: const EdgeInsets.only(bottom: 6), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('${e.key+1}. ', style: const TextStyle(fontWeight: FontWeight.bold, color: blue)),
      Expanded(child: Text(e.value)),
    ]))),
  ])));
}

class LessonPage extends StatelessWidget {
  final Map<String, dynamic> lesson;
  const LessonPage({super.key, required this.lesson});
  @override
  Widget build(BuildContext context) {
    final points = (lesson['content'] as List).cast<String>();
    final questions = (lesson['questions'] as List).cast<Map<String,dynamic>>();
    return Scaffold(
      appBar: AppBar(title: const Text('පාඩම')),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Text(lesson['title'] as String, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: navy)),
        const SizedBox(height: 8),
        Text(lesson['summary'] as String, style: const TextStyle(color: Colors.black54)),
        const SizedBox(height: 18),
        const Text('පාඩමේ අන්තර්ගතය', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: navy)),
        const SizedBox(height: 8),
        ...points.asMap().entries.map((e) => Card(child: Padding(padding: const EdgeInsets.all(14), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          CircleAvatar(radius: 13, backgroundColor: const Color(0xFFE6F0FA), child: Text('${e.key+1}', style: const TextStyle(color: navy, fontSize: 12))),
          const SizedBox(width: 10), Expanded(child: Text(e.value, style: const TextStyle(fontSize: 15))),
        ])))),
        if (lesson['lesson_plan'] is Map<String,dynamic>) ...[
          const SizedBox(height: 16),
          const Text('ගුරුවරයෙකු සමඟ පාඩම ඉගෙනගනිමු', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: navy)),
          const SizedBox(height: 8),
          _teachingSection('අද පාඩමෙන් ඉගෙනගන්නේ', lesson['lesson_plan']['objectives']),
          _teachingSection('පෙර දැනුම මතක් කරගනිමු', lesson['lesson_plan']['prior_knowledge']),
          _teachingSection('ගුරුවරයා පැහැදිලි කරයි', lesson['lesson_plan']['teacher_explanation']),
          Card(color: const Color(0xFFEAF3FC), child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('උදාහරණයක් බලමු', style: TextStyle(fontWeight: FontWeight.bold, color: navy)),
            const SizedBox(height: 8), Text(lesson['lesson_plan']['worked_example'] ?? ''),
          ]))),
          _teachingSection('එකට පුහුණු වෙමු', lesson['lesson_plan']['guided_practice']),
          _teachingSection('දැන් ඔබම කර බලන්න', lesson['lesson_plan']['independent_practice']),
          _teachingSection('ඔබට තේරුණාද බලමු', lesson['lesson_plan']['formative_assessment']),
          Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('තව ටිකක් පුහුණු වෙමු', style: TextStyle(fontWeight: FontWeight.bold, color: navy)),
            const SizedBox(height: 8), Text(lesson['lesson_plan']['remedial_support'] ?? ''),
          ]))),
        ],
        const SizedBox(height: 14),
        Card(color: const Color(0xFFEAF3FC), child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('පුහුණු ක්‍රියාකාරකම', style: TextStyle(fontWeight: FontWeight.bold, color: navy)),
          const SizedBox(height: 8), Text(lesson['activity'] as String),
        ]))),
        const SizedBox(height: 18),
        FilledButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => QuizPage(lesson: lesson))),
          icon: const Icon(Icons.quiz), label: Text('ප්‍රශ්න පුහුණුව (${questions.length})')),
        const SizedBox(height: 10),
        OutlinedButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PaperGeneratorPage(lesson: lesson))),
          icon: const Icon(Icons.description), label: const Text('මෙම පාඩමට ප්‍රශ්න පත්‍රයක් සාදන්න')),
      ]),
    );
  }
}

class PaperGeneratorPage extends StatefulWidget {
  final Map<String,dynamic> lesson;
  const PaperGeneratorPage({super.key, required this.lesson});
  @override
  State<PaperGeneratorPage> createState() => _PaperGeneratorPageState();
}

class _PaperGeneratorPageState extends State<PaperGeneratorPage> {
  int count = 10;
  int seed = 1;
  late List<Map<String,dynamic>> paper;
  bool busy = false;

  @override
  void initState() { super.initState(); _generate(); }
  void _generate() {
    final total = (widget.lesson['questions'] as List).length;
    paper = LessonPaperService.generate(widget.lesson, count: count.clamp(1,total), seed: seed);
  }
  Future<void> _run(Future<void> Function() action) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await action();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('ක්‍රියාවලිය අසාර්ථකයි: $error'),
            duration: const Duration(seconds: 8),
            action: SnackBarAction(label: 'OK', onPressed: () {}),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = (widget.lesson['questions'] as List).length;
    return Scaffold(
      appBar: AppBar(title: const Text('ප්‍රශ්න පත්‍ර නිර්මාණය')),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Text(widget.lesson['title'] as String, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: navy)),
        const SizedBox(height: 8),
        Text('ප්‍රශ්න ගණන: $count / $total'),
        Slider(value: count.toDouble(), min: 1, max: total.toDouble(), divisions: total > 1 ? total-1 : null,
          label: '$count', onChanged: (v) => setState(() { count=v.round(); _generate(); })),
        FilledButton.icon(onPressed: () => setState(() { seed++; _generate(); }),
          icon: const Icon(Icons.shuffle), label: const Text('අලුත් ප්‍රශ්න පත්‍රයක් සාදන්න')),
        const SizedBox(height: 12),
        ...paper.asMap().entries.map((e) => Card(child: Padding(padding: const EdgeInsets.all(12), child: Text('${e.key+1}. ${e.value['q']}')))),
        const SizedBox(height: 14),
        FilledButton.icon(onPressed: busy ? null : () => _run(() => LessonPaperService.printPaper(widget.lesson['title'], paper)),
          icon: const Icon(Icons.print), label: const Text('A4 ප්‍රශ්න පත්‍රය Print කරන්න')),
        OutlinedButton.icon(onPressed: busy ? null : () => _run(() => LessonPaperService.printAnswers(widget.lesson['title'], paper)),
          icon: const Icon(Icons.fact_check), label: const Text('වෙනම A4 Answer Sheet Print කරන්න')),
        OutlinedButton.icon(onPressed: busy ? null : () => _run(() => LessonPaperService.sharePaper(widget.lesson['title'], paper, answers: false)),
          icon: const Icon(Icons.share), label: const Text('WhatsApp / Share – ප්‍රශ්න පත්‍රය')),
        OutlinedButton.icon(onPressed: busy ? null : () => _run(() => LessonPaperService.sharePaper(widget.lesson['title'], paper, answers: true)),
          icon: const Icon(Icons.share), label: const Text('WhatsApp / Share – Answer Sheet')),
        if (busy) const Center(child: Padding(padding: EdgeInsets.all(12), child: CircularProgressIndicator())),
        const SizedBox(height: 8),
        const Text('සටහන: Share බොත්තමෙන් Android/Windows share menu එක විවෘත වේ. WhatsApp තෝරා යැවිය හැක.', style: TextStyle(color: Colors.black54, fontSize: 12)),
      ]),
    );
  }
}

class QuizPage extends StatefulWidget {
  final Map<String, dynamic> lesson;
  const QuizPage({super.key, required this.lesson});
  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  int questionIndex = 0;
  int selected = -1;
  int score = 0;
  bool checked = false;
  bool finished = false;

  @override
  Widget build(BuildContext context) {
    final questions = (widget.lesson['questions'] as List).cast<Map<String, dynamic>>();
    if (questions.isEmpty) {
      return Scaffold(appBar: AppBar(title: const Text('ප්‍රශ්න පුහුණුව')),
        body: const Center(child: Text('තවම ප්‍රශ්න එකතු කර නැත.')));
    }
    if (finished) {
      return Scaffold(
        appBar: AppBar(backgroundColor: navy, foregroundColor: Colors.white, title: const Text('පුහුණුව අවසන්')),
        body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(
          mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.emoji_events, color: Colors.amber, size: 64),
            const SizedBox(height: 12),
            const Text('ඔබේ ප්‍රතිඵලය', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: navy)),
            const SizedBox(height: 8),
            Text('$score / ${questions.length}', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
            Text('නිවැරදි පිළිතුරු: $score  •  වැරදි පිළිතුරු: ${questions.length - score}'),
            const SizedBox(height: 20),
            FilledButton.icon(onPressed: () => setState(() { questionIndex=0; selected=-1; score=0; checked=false; finished=false; }),
              icon: const Icon(Icons.refresh), label: const Text('නැවත පුහුණු වන්න')),
          ],
        ))),
      );
    }
    final q = questions[questionIndex];
    final options = (q['options'] as List).cast<String>();
    final answer = q['answer'] as int;
    return Scaffold(
      appBar: AppBar(backgroundColor: navy, foregroundColor: Colors.white, title: const Text('ප්‍රශ්න පුහුණුව')),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Text(widget.lesson['title'] as String, style: const TextStyle(color: navy, fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        LinearProgressIndicator(value: (questionIndex + 1) / questions.length),
        const SizedBox(height: 8),
        Text('ප්‍රශ්නය ${questionIndex + 1} / ${questions.length}    ලකුණු: $score',
          style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w600)),
        const SizedBox(height: 18),
        Text(q['q'] as String, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        ...List.generate(options.length, (i) => Card(child: RadioListTile<int>(
          value: i, groupValue: selected, onChanged: checked ? null : (v) => setState(() => selected = v!),
          title: Text(options[i])))),
        const SizedBox(height: 12),
        if (!checked)
          FilledButton(onPressed: selected < 0 ? null : () => setState(() { checked = true; if (selected == answer) score++; }),
            child: const Text('පිළිතුර පරීක්ෂා කරන්න')),
        if (checked) ...[
          Card(color: selected == answer ? const Color(0xFFE5F5E9) : const Color(0xFFFFF0E8),
            child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(selected == answer ? 'නිවැරදියි! 🎉' : 'නැවත උත්සාහ කරමු', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
              const SizedBox(height: 6), Text(q['why'] as String),
            ]))),
          const SizedBox(height: 12),
          FilledButton.icon(onPressed: () async {
            if (questionIndex + 1 < questions.length) {
              setState(() { questionIndex++; selected=-1; checked=false; });
            } else {
              final id = widget.lesson['id']?.toString() ?? widget.lesson['title'].toString();
              final xp = await LearningProgress.awardLesson(id, score, questions.length);
              if (mounted) setState(() { finished=true; });
              if (mounted) ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('ජයග්‍රහණයක්! ඔබට XP ලකුණු එකතු වුණා. මුළු ලකුණු: $xp ⭐')),
              );
            }
          }, icon: const Icon(Icons.arrow_forward), label: Text(questionIndex + 1 < questions.length ? 'ඊළඟ ප්‍රශ්නය' : 'ප්‍රතිඵල බලන්න')),
        ],
      ]),
    );
  }
}
