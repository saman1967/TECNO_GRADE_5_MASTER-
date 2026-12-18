import 'package:flutter/material.dart';

const Color navy = Color(0xFF102A56);

void main() => runApp(const TecnoGrade5App());

class TecnoGrade5App extends StatelessWidget {
  const TecnoGrade5App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TECNO GRADE 5 MASTER',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1769AA)),
        scaffoldBackgroundColor: const Color(0xFFF7F9FC),
      ),
      home: const StudentDashboard(),
    );
  }
}

class StudentDashboard extends StatelessWidget {
  const StudentDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final modules = <(String, String, IconData)>[
      ('පාඩම්', 'විෂය නිර්දේශය අනුව ඉගෙනගන්න', Icons.menu_book_rounded),
      ('ප්‍රශ්න පුහුණුව', 'දිනපතා ප්‍රශ්න විසඳන්න', Icons.quiz_rounded),
      ('විභාග මධ්‍යස්ථානය', 'ආදර්ශ විභාග පුහුණුව', Icons.assignment_rounded),
      ('AI ගුරුතුමා', 'සිංහලෙන් ප්‍රශ්න අහන්න', Icons.smart_toy_rounded),
      ('මගේ ප්‍රගතිය', 'ලකුණු සහ ඉගෙනුම් වාර්තා', Icons.insights_rounded),
      ('දෙමාපිය පාලකය', 'දරුවාගේ ඉගෙනුම නිරීක්ෂණය', Icons.family_restroom_rounded),
    ];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF102A56),
        foregroundColor: Colors.white,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('TECNO GRADE 5 MASTER', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            Text('SMART SCHOLARSHIP LEARNING SYSTEM', style: TextStyle(fontSize: 10)),
          ],
        ),
      ),
      body: LayoutBuilder(builder: (context, constraints) {
        final columns = constraints.maxWidth > 700 ? 3 : constraints.maxWidth > 480 ? 2 : 1;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1050),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [navy, Color(0xFF1769AA)]),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ආයුබෝවන්! 👋', style: TextStyle(color: Colors.white70)),
                        SizedBox(height: 8),
                        Text('ශිෂ්‍යත්වයට අදත් සූදානම් වෙමු!',
                          style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                        SizedBox(height: 8),
                        Text('ඔබේ දැනුම දිනෙන් දින වැඩි කරගන්න.',
                          style: TextStyle(color: Colors.white)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text('ඉගෙනුම් මධ්‍යස්ථානය',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: navy)),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: modules.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns, crossAxisSpacing: 12, mainAxisSpacing: 12, mainAxisExtent: 125),
                    itemBuilder: (context, index) {
                      final item = modules[index];
                      return Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('${item.$1} – ඉදිරි අදියරකදී සක්‍රීය වේ.'))),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Row(children: [
                              Icon(item.$3, color: const Color(0xFF1769AA), size: 30),
                              const SizedBox(width: 12),
                              Expanded(child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.$1, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 5),
                                  Text(item.$2, style: const TextStyle(fontSize: 11, color: Colors.black54)),
                                ],
                              )),
                            ]),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  const Text('Phase 01 Foundation preview. Lessons, examinations, offline content and AI services will be integrated in subsequent phases.',
                    style: TextStyle(fontSize: 12, color: Colors.black54)),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}
