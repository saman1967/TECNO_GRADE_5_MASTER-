import 'dart:math';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

class LessonPaperService {
  static List<Map<String, dynamic>> generate(
    Map<String, dynamic> lesson, {int count = 10, int seed = 0}) {
    final all = (lesson['questions'] as List? ?? const [])
        .cast<Map<String, dynamic>>();
    final items = List<Map<String, dynamic>>.from(all);
    items.shuffle(Random(seed == 0 ? DateTime.now().microsecondsSinceEpoch : seed));
    return items.take(min(count, items.length)).toList();
  }

  static Future<Uint8List> _buildPdf({
    required String title,
    required String lessonTitle,
    required List<Map<String, dynamic>> questions,
    required bool answerSheet,
  }) async {
    final doc = pw.Document();
    final fontText = await rootBundle.loadString('assets/fonts/NotoSansSinhala-Regular.ttf.b64');
    final fontBytes = base64Decode(fontText.replaceAll(RegExp(r'\\s+'), ''));
    final sinhalaFont = pw.Font.ttf(ByteData.sublistView(fontBytes));
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(34),
      theme: pw.ThemeData.withFont(base: sinhalaFont, bold: sinhalaFont),
      build: (context) => [
        pw.Text('TECNO GRADE 5 MASTER', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 5),
        pw.Text(title, style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 4),
        pw.Text('පාඩම: $lessonTitle'),
        pw.SizedBox(height: 12),
        pw.Row(children: [
          pw.Expanded(child: pw.Text('නම: ........................................')),
          pw.Text('දිනය: ........................'),
        ]),
        pw.SizedBox(height: 14),
        ...List.generate(questions.length, (i) {
          final q = questions[i];
          if (answerSheet) {
            final opts = (q['options'] as List? ?? const []).cast<String>();
            final a = q['answer'] as int? ?? -1;
            final answer = a >= 0 && a < opts.length ? opts[a] : '—';
            return pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 10),
              child: pw.Text('${i + 1}. $answer', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            );
          }
          final opts = (q['options'] as List? ?? const []).cast<String>();
          return pw.Container(
            margin: const pw.EdgeInsets.only(bottom: 13),
            child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
              pw.Text('${i + 1}. ${q['q']}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 4),
              ...List.generate(opts.length, (j) =>
                pw.Padding(padding: const pw.EdgeInsets.only(left: 12, top: 2),
                  child: pw.Text('${String.fromCharCode(65 + j)}. ${opts[j]}'))),
            ]),
          );
        }),
        if (!answerSheet) pw.SizedBox(height: 18),
        if (!answerSheet) pw.Text('සියලු ප්‍රශ්නවලට පිළිතුරු සපයන්න.'),
      ],
    ));
    return doc.save();
  }

  static Future<void> printPaper(String lessonTitle, List<Map<String,dynamic>> questions) async {
    final bytes = await _buildPdf(title: 'ප්‍රශ්න පත්‍රය', lessonTitle: lessonTitle, questions: questions, answerSheet: false);
    await Printing.layoutPdf(onLayout: (_) async => bytes);
  }

  static Future<void> printAnswers(String lessonTitle, List<Map<String,dynamic>> questions) async {
    final bytes = await _buildPdf(title: 'පිළිතුරු පත්‍රය', lessonTitle: lessonTitle, questions: questions, answerSheet: true);
    await Printing.layoutPdf(onLayout: (_) async => bytes);
  }

  static Future<void> sharePaper(String lessonTitle, List<Map<String,dynamic>> questions, {required bool answers}) async {
    final bytes = await _buildPdf(
      title: answers ? 'පිළිතුරු පත්‍රය' : 'ප්‍රශ්න පත්‍රය',
      lessonTitle: lessonTitle, questions: questions, answerSheet: answers);
    final name = answers ? 'TECNO_Answer_Sheet.pdf' : 'TECNO_Question_Paper.pdf';
    await Share.shareXFiles([XFile.fromData(bytes, mimeType: 'application/pdf', name: name)],
      text: answers ? 'TECNO Grade 5 – Answer Sheet' : 'TECNO Grade 5 – Question Paper');
  }
}
