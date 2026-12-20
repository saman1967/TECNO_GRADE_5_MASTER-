import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/grade5_ai_service.dart';

class AiStudyPage extends StatefulWidget {
  const AiStudyPage({super.key});
  @override
  State<AiStudyPage> createState() => _AiStudyPageState();
}
class _AiStudyPageState extends State<AiStudyPage> with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  final _topic = TextEditingController();
  final _question = TextEditingController();
  final _studentAnswer = TextEditingController();
  String _subject = 'ගණිතය', _difficulty = 'මධ්‍යම', _model = 'gemini-3.5-flash-lite';
  bool _busy = false;
  Map<String, dynamic>? _generated, _explanation;
  String? _error;

  @override
  void initState() { super.initState(); _tabs = TabController(length: 2, vsync: this); _loadModel(); }
  Future<void> _loadModel() async {
    final prefs = await SharedPreferences.getInstance();
    final savedModel = prefs.getString('g5_ai_model') ?? _model;
    const supportedModels = ['gemini-3.5-flash-lite', 'gemini-3.8-flash'];
    final selectedModel = supportedModels.contains(savedModel)
        ? savedModel : 'gemini-3.5-flash-lite';
    if (selectedModel != savedModel) {
      await prefs.setString('g5_ai_model', selectedModel);
    }
    if (mounted) setState(() => _model = selectedModel);
  }
  @override
  void dispose() { _tabs.dispose(); _topic.dispose(); _question.dispose(); _studentAnswer.dispose(); super.dispose(); }

  Future<void> _generate() async {
    setState(() { _busy = true; _error = null; _generated = null; });
    try {
      final result = await Grade5AiService().generateQuestion(
        subject: _subject, topic: _topic.text.trim(), difficulty: _difficulty, model: _model);
      if (mounted) setState(() => _generated = result['result'] is Map<String, dynamic>
        ? result['result'] as Map<String, dynamic> : result);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _explain() async {
    if (_question.text.trim().isEmpty || _studentAnswer.text.trim().isEmpty) {
      setState(() => _error = 'ප්‍රශ්නය සහ ඔබ ලබාදුන් පිළිතුර ඇතුළත් කරන්න.');
      return;
    }
    setState(() { _busy = true; _error = null; _explanation = null; });
    try {
      final result = await Grade5AiService().explainAnswer(
        question: _question.text.trim(), studentAnswer: _studentAnswer.text.trim(), model: _model);
      if (mounted) setState(() => _explanation = result['result'] is Map<String, dynamic>
        ? result['result'] as Map<String, dynamic> : result);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _resultCard(Map<String, dynamic> data) {
    final options = data['options'];
    final heading = (data['question'] ?? data['correct_answer'] ?? 'AI පිළිතුර').toString();
    return Card(child: Padding(padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(heading, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
        if (options is List) ...options.map((item) => Padding(
          padding: const EdgeInsets.only(top: 8), child: Text('• ' + item.toString(), style: const TextStyle(fontSize: 16)))),
        if (data['answer'] != null) Padding(padding: const EdgeInsets.only(top: 12),
          child: Text('නිවැරදි පිළිතුර: ' + data['answer'].toString(),
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green))),
        if (data['correct_answer'] != null) Padding(padding: const EdgeInsets.only(top: 12),
          child: Text('නිවැරදි පිළිතුර: ' + data['correct_answer'].toString(),
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green))),
        if (data['explanation'] != null) Padding(padding: const EdgeInsets.only(top: 10),
          child: Text('පැහැදිලි කිරීම: ' + data['explanation'].toString())),
        if (data['steps'] != null) Padding(padding: const EdgeInsets.only(top: 8),
          child: Text('පියවර: ' + data['steps'].toString())),
        if (data['tip'] != null) Padding(padding: const EdgeInsets.only(top: 8),
          child: Text('මතක තබාගන්න: ' + data['tip'].toString())),
        if (data['is_correct'] != null) Padding(padding: const EdgeInsets.only(top: 8),
          child: Text(data['is_correct'] == true ? 'ඔබගේ පිළිතුර නිවැරදියි.' : 'ඔබගේ පිළිතුර නිවැරදි නැහැ.')),
      ])));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('AI ඉගෙනුම් සහායක'),
      bottom: TabBar(controller: _tabs, tabs: const [
        Tab(text: 'ප්‍රශ්න Generator'), Tab(text: 'Answer Generator'),
      ])),
    body: Column(children: [
      if (_error != null) Padding(padding: const EdgeInsets.all(12),
        child: Text(_error!, style: const TextStyle(color: Colors.red))),
      Expanded(child: TabBarView(controller: _tabs, children: [
        ListView(padding: const EdgeInsets.all(16), children: [
          DropdownButtonFormField<String>(value: _subject, decoration: const InputDecoration(labelText: 'විෂය'),
            items: ['ගණිතය','සිංහල','පරිසරය','බුද්ධි පරීක්ෂණය']
              .map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
            onChanged: (v) => setState(() => _subject = v ?? _subject)),
          const SizedBox(height: 12),
          TextField(controller: _topic, decoration: const InputDecoration(
            labelText: 'පාඩම / මාතෘකාව', hintText: 'උදා: භාග, වචන අර්ථ, ශාක')),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(value: _difficulty,
            decoration: const InputDecoration(labelText: 'අපහසුතා මට්ටම'),
            items: ['පහසු','මධ්‍යම','අභියෝගාත්මක']
              .map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
            onChanged: (v) => setState(() => _difficulty = v ?? _difficulty)),
          const SizedBox(height: 16),
          FilledButton.icon(onPressed: _busy ? null : _generate, icon: const Icon(Icons.auto_awesome),
            label: Text(_busy ? 'ප්‍රශ්නය සකස් කරමින්...' : 'AI ප්‍රශ්නයක් සාදන්න')),
          if (_generated != null) _resultCard(_generated!),
        ]),
        ListView(padding: const EdgeInsets.all(16), children: [
          TextField(controller: _question, maxLines: 4,
            decoration: const InputDecoration(labelText: 'ප්‍රශ්නය', hintText: 'ඔබට තේරුම් ගැනීමට අවශ්‍ය ප්‍රශ්නය ලියන්න')),
          const SizedBox(height: 12),
          TextField(controller: _studentAnswer, maxLines: 2,
            decoration: const InputDecoration(labelText: 'ඔබගේ පිළිතුර', hintText: 'ඔබ සිතන පිළිතුර ලියන්න')),
          const SizedBox(height: 16),
          FilledButton.icon(onPressed: _busy ? null : _explain, icon: const Icon(Icons.lightbulb_outline),
            label: Text(_busy ? 'පිළිතුර සකස් කරමින්...' : 'නිවැරදි පිළිතුර හා පැහැදිලි කිරීම ලබාගන්න')),
          if (_explanation != null) _resultCard(_explanation!),
        ]),
      ])),
    ]),
  );
}
