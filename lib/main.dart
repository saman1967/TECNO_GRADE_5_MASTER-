import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'pages/ai_study_page.dart';
import 'pages/curriculum_lessons_page.dart';
import 'pages/settings_page.dart';
import 'services/grade5_license_service.dart';

const navy = Color(0xFF102A56);
const blue = Color(0xFF1769AA);
void main() => runApp(const TecnoGrade5App());

class Q {
  final String paper, area, prompt, explain;
  final List<String> options;
  final int answer;
  const Q(this.paper, this.area, this.prompt, this.options, this.answer, this.explain);
}

const bank = <Q>[
  Q('I','රටා','2, 4, 6, 8, __?',['9','10','11','12'],1,'සෑම වාරයකම 2 බැගින් වැඩි වේ.'),
  Q('I','සංඛ්‍යා තර්කය','5, 10, 20, 40, __?',['45','60','70','80'],3,'සෑම සංඛ්‍යාවක්ම 2න් ගුණ කර ඇත.'),
  Q('I','තර්කය','සියලු රෝස මල් වේ. සියලු රෝස මල්වලට සුවඳ ඇත. නිවැරදි නිගමනය?',['සියලු මල් රෝසය','සියලු රෝස මල්වලට සුවඳ ඇත','සුවඳ ඇති සියල්ල රෝසය','කිසිදු රෝස මලකට සුවඳ නැත'],1,'දී ඇති ප්‍රකාශ දෙකෙන් මෙම නිගමනය ලැබේ.'),
  Q('I','දිශා','නිමල් උතුරට මුහුණලා සිටී. දකුණට හැරුණොත්?',['නැගෙනහිර','බටහිර','දකුණ','උතුර'],2,'අංශක 180ක් හැරීමෙන් දකුණ ලැබේ.'),
  Q('II','ගණිතය','248 + 135 = ?',['373','383','393','403'],1,'248 + 135 = 383.'),
  Q('II','ගණිතය','දිග 8 cm හා පළල 5 cm වූ සෘජුකෝණාස්‍රයක වර්ගඵලය?',['13 cm²','26 cm²','40 cm²','80 cm²'],2,'වර්ගඵලය = දිග × පළල = 40 cm².'),
  Q('II','සිංහල','“අඳුර” යන වචනයට විරුද්ධ පදය?',['රෑ','එළිය','සෙවණ','කළු'],1,'අඳුරට විරුද්ධ අර්ථය එළියයි.'),
  Q('II','පරිසරය','ශාක ආහාර නිපදවීමට භාවිත කරන ප්‍රධාන ශක්ති ප්‍රභවය?',['සඳ එළිය','හිරු එළිය','ශබ්දය','සුළඟ'],1,'ශාක ප්‍රභාසංස්ලේෂණයට හිරු එළිය භාවිත කරයි.'),
];

class TecnoGrade5App extends StatelessWidget {
  const TecnoGrade5App({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'TECNO GRADE 5 MASTER', debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: blue),
      appBarTheme: const AppBarTheme(backgroundColor: navy, foregroundColor: Colors.white)),
    home: const LicenseGate(),
  );
}

class LicenseGate extends StatefulWidget {
  const LicenseGate({super.key});
  @override
  State<LicenseGate> createState() => _LicenseGateState();
}

class _LicenseGateState extends State<LicenseGate> {
  bool _checking = true;
  bool _active = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _verifyAtStartup();
  }

  Future<void> _verifyAtStartup() async {
    try {
      final profile = await Grade5LicenseService().savedProfile();
      final hasProfile = (profile['client_name'] ?? '').trim().isNotEmpty &&
          (profile['business_name'] ?? '').trim().isNotEmpty &&
          (profile['phone'] ?? '').trim().isNotEmpty;
      if (!hasProfile) {
        if (mounted) setState(() => _checking = false);
        return;
      }
      final result = await Grade5LicenseService().refresh();
      final status = (result['status'] ?? result['license_status'] ?? '').toString().toUpperCase();
      final active = result['active'] == true || result['valid'] == true ||
          status == 'ACTIVE' || status == 'VALID';
      if (!mounted) return;
      setState(() { _active = active; _checking = false; });
    } catch (e) {
      if (!mounted) return;
      setState(() { _error = e.toString(); _checking = false; });
    }
  }

  void _onActivated() {
    if (mounted) setState(() => _active = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(body: Center(child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [CircularProgressIndicator(), SizedBox(height: 14),
          Text('TECNO License V2 පරීක්ෂා කරමින්...')],
      )));
    }
    if (_active) return const Dashboard();
    return Grade5LicensePage(gateMode: true, onActivated: _onActivated,
      startupError: _error);
  }
}

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});
  @override
  State<Dashboard> createState() => _DashboardState();
}
class _DashboardState extends State<Dashboard> {
  int xp = 0, done = 0;
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() { xp = prefs.getInt('xp') ?? 0; done = prefs.getInt('done') ?? 0; });
  }
  Future<void> _award(int score, int total) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('xp', (prefs.getInt('xp') ?? 0) + score * 10);
    await prefs.setInt('done', (prefs.getInt('done') ?? 0) + 1);
    await _load();
  }
  void _openPaper(String paper) {
    final questions = bank.where((q) => q.paper == paper).toList();
    Navigator.push(context, MaterialPageRoute(builder: (_) => QuizPage(
      questions: questions, title: paper == 'I' ? 'I පත්‍රය – පුහුණුව' : 'II පත්‍රය – පුහුණුව',
      onComplete: _award,
    )));
  }
  Widget _tile(String title, String subtitle, IconData icon, VoidCallback action) => Card(
    child: ListTile(leading: Icon(icon, color: blue, size: 30),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle), trailing: const Icon(Icons.chevron_right), onTap: action),
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('TECNO GRADE 5 MASTER')),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      Container(padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(gradient: const LinearGradient(colors: [navy, blue]), borderRadius: BorderRadius.circular(20)),
        child: const Text('ශිෂ්‍යත්වයට අපි සූදානම් වෙමු! 🌟',
          style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold))),
      Card(child: ListTile(title: const Text('මගේ ඉගෙනුම් ප්‍රගතිය'),
        subtitle: Text('ලකුණු: ' + xp.toString() + ' XP  •  පුහුණු: ' + done.toString()))),
      _tile('විෂය නිර්දේශය අනුව පාඩම්','සෑම පාඩමක්ම පියවරෙන් පියවර ඉගෙනගන්න',Icons.auto_stories,
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CurriculumLessonsPage()))),
      _tile('AI ප්‍රශ්න හා පිළිතුරු','Gemini AI • ප්‍රශ්න සාදන්න • පිළිතුරු පැහැදිලි කරන්න',
        Icons.auto_awesome, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AiStudyPage()))),
      _tile('I පත්‍රය','බුද්ධි පරීක්ෂණය • රටා • තර්කය',Icons.psychology,() => _openPaper('I')),
      _tile('II පත්‍රය','සිංහල • ගණිතය • පරිසරය',Icons.menu_book,() => _openPaper('II')),
      _tile('කාලය මැනෙන ආදර්ශ විභාගය','මිශ්‍ර ප්‍රශ්න පුහුණුව',Icons.timer,() => Navigator.push(context,
        MaterialPageRoute(builder: (_) => QuizPage(questions: bank.toList(), title: 'ආදර්ශ විභාගය', timed: true, onComplete: _award)))),
      _tile('දින 365 ඉගෙනුම් සැලැස්ම','දිනපතා පුහුණු ඉලක්ක',Icons.calendar_month,() => Navigator.push(context,
        MaterialPageRoute(builder: (_) => const PlanPage()))),
      _tile('Settings / License','AI model • License activation • App settings',Icons.settings,
        () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsPage()))),
      const Text('මෙහි ඇති offline ප්‍රශ්න ආදර්ශ පමණි. නිල ප්‍රශ්න බැංකුව ගුරු සමාලෝචනයෙන් තහවුරු කළ යුතුය.',
        style: TextStyle(fontSize: 12, color: Colors.black54)),
    ]),
  );
}

class QuizPage extends StatefulWidget {
  final List<Q> questions;
  final String title;
  final bool timed;
  final Future<void> Function(int, int) onComplete;
  const QuizPage({super.key, required this.questions, required this.title, this.timed = false, required this.onComplete});
  @override
  State<QuizPage> createState() => _QuizPageState();
}
class _QuizPageState extends State<QuizPage> {
  int index = 0, score = 0, seconds = 900;
  int? selected;
  bool checked = false, finished = false;
  Timer? timer;
  @override
  void initState() {
    super.initState();
    if (widget.timed) {
      timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted || finished) return;
        if (seconds > 0) { setState(() => seconds--); } else { _finish(); }
      });
    }
  }
  @override
  void dispose() { timer?.cancel(); super.dispose(); }
  Future<void> _finish() async {
    if (finished) return;
    timer?.cancel();
    setState(() => finished = true);
    await widget.onComplete(score, widget.questions.length);
  }
  @override
  Widget build(BuildContext context) {
    if (finished) {
      return Scaffold(appBar: AppBar(title: Text(widget.title)),
        body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('ඔබේ ලකුණු: ' + score.toString() + ' / ' + widget.questions.length.toString(),
            style: const TextStyle(fontSize: 24)),
          FilledButton(onPressed: () => Navigator.pop(context), child: const Text('අවසන්')),
        ])));
    }
    final question = widget.questions[index];
    return Scaffold(
      appBar: AppBar(title: Text(widget.title), actions: [
        if (widget.timed) Padding(padding: const EdgeInsets.all(14),
          child: Text((seconds ~/ 60).toString() + ':' + (seconds % 60).toString().padLeft(2, '0'))),
      ]),
      body: Padding(padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          LinearProgressIndicator(value: (index + 1) / widget.questions.length),
          Text('ප්‍රශ්නය ' + (index + 1).toString() + ' / ' + widget.questions.length.toString() + ' • ' + question.area),
          const SizedBox(height: 16),
          Text(question.prompt, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
          ...List.generate(question.options.length, (i) => Padding(
            padding: const EdgeInsets.only(top: 8),
            child: OutlinedButton(onPressed: checked ? null : () => setState(() => selected = i),
              style: OutlinedButton.styleFrom(backgroundColor: checked && i == question.answer
                ? Colors.green.shade100 : selected == i ? Colors.blue.shade100 : null),
              child: Text(question.options[i])),
          )),
          if (checked) Text((selected == question.answer ? 'නිවැරදියි! ' :
            'නිවැරදි පිළිතුර: ' + question.options[question.answer]) + '\n' + question.explain),
          const Spacer(),
          FilledButton(
            onPressed: !checked
              ? (selected == null ? null : () => setState(() { checked = true; if (selected == question.answer) score++; }))
              : () => index + 1 == widget.questions.length ? _finish() :
                setState(() { index++; selected = null; checked = false; }),
            child: Text(checked ? (index + 1 == widget.questions.length ? 'ප්‍රතිඵල' : 'ඊළඟ') : 'පිළිතුර තහවුරු කරන්න'),
          ),
        ]),
      ),
    );
  }
}

class PlanPage extends StatelessWidget {
  const PlanPage({super.key});
  @override
  Widget build(BuildContext context) {
    const plan = [
      ('සඳුදා','I පත්‍රය – සංඛ්‍යා හා රටා'), ('අඟහරුවාදා','සිංහල – කියවීම හා භාෂාව'),
      ('බදාදා','ගණිතය – ගණනය හා ගැටලු'), ('බ්‍රහස්පතින්දා','පරිසරය – නිරීක්ෂණ හා දැනුම'),
      ('සිකුරාදා','I පත්‍රය – රූප හා තර්කය'), ('සෙනසුරාදා','II පත්‍රය – මිශ්‍ර ප්‍රශ්න'),
      ('ඉරිදා','සතියේ නැවත පුහුණුව'),
    ];
    final day = (DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays + 1).clamp(1, 365);
    return Scaffold(appBar: AppBar(title: const Text('දින 365 ඉගෙනුම් සැලැස්ම')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text('අද: දින ' + day.toString() + ' / 365',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const Text('දිනපතා මිනිත්තු 20–30ක් පුහුණු වන්න. සතිපතා මෙම රටාව නැවත භාවිත කරන්න.'),
        ...plan.map((item) => Card(child: ListTile(title: Text(item.$1), subtitle: Text(item.$2)))),
      ]));
  }
}
