import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/grade5_license_service.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}
class _SettingsPageState extends State<SettingsPage> {
  String _model = 'gemini-3.5-flash-lite';
  bool _sound = true;
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final savedModel = prefs.getString('g5_ai_model') ?? _model;
    const supportedModels = ['gemini-3.5-flash-lite', 'gemini-3.8-flash'];
    final selectedModel = supportedModels.contains(savedModel)
        ? savedModel : 'gemini-3.5-flash-lite';
    if (selectedModel != savedModel) {
      await prefs.setString('g5_ai_model', selectedModel);
    }
    if (!mounted) return;
    setState(() { _model = selectedModel; _sound = prefs.getBool('g5_sound') ?? true; });
  }
  Future<void> _saveModel(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('g5_ai_model', value);
    if (mounted) setState(() => _model = value);
  }
  Future<void> _saveSound(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('g5_sound', value);
    if (mounted) setState(() => _sound = value);
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Settings')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      const Text('AI සැකසුම්', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
      DropdownButtonFormField<String>(value: _model, decoration: const InputDecoration(labelText: 'Gemini AI Model'),
        items: const [
          DropdownMenuItem(value: 'gemini-3.5-flash-lite', child: Text('Gemini 3.5 Flash-Lite · Recommended')),
          DropdownMenuItem(value: 'gemini-3.8-flash', child: Text('Gemini 3.8 Flash')),
        ], onChanged: (value) { if (value != null) _saveModel(value); }),
      SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('ශබ්ද / Sound'),
        subtitle: const Text('App sound preference'), value: _sound, onChanged: _saveSound),
      const Divider(height: 32),
      const Text('License Management', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
      ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.verified_user_outlined),
        title: const Text('TECNO Universal License V2'),
        subtitle: const Text('Activation request • Approval • Expiry status'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const Grade5LicensePage()))),
      const SizedBox(height: 12),
      const Text('API keys are not stored in this app. Gemini access is handled by the secure TECNO server.',
        style: TextStyle(fontSize: 12, color: Colors.black54)),
    ]));
}

class Grade5LicensePage extends StatefulWidget {
  final bool gateMode;
  final VoidCallback? onActivated;
  final String? startupError;
  const Grade5LicensePage({super.key, this.gateMode = false, this.onActivated, this.startupError});
  @override
  State<Grade5LicensePage> createState() => _LicensePageState();
}
class _LicensePageState extends State<Grade5LicensePage> {
  final _name = TextEditingController(), _business = TextEditingController();
  final _phone = TextEditingController(), _email = TextEditingController(), _address = TextEditingController();
  bool _busy = false;
  String _status = 'NOT_CHECKED';
  String _message = 'ඔබගේ license තත්ත්වය පරීක්ෂා කරන්න හෝ activation ඉල්ලීමක් යවන්න.';
  @override
  void initState() { super.initState(); _loadProfile(); }
  Future<void> _loadProfile() async {
    final profile = await Grade5LicenseService().savedProfile();
    if (!mounted) return;
    _name.text = profile['client_name'] ?? '';
    _business.text = profile['business_name'] ?? '';
    _phone.text = profile['phone'] ?? '';
    _email.text = profile['email'] ?? '';
    _address.text = profile['business_address'] ?? '';
  }
  Future<void> _run(bool request) async {
    if (request && (_name.text.trim().isEmpty || _business.text.trim().isEmpty || _phone.text.trim().isEmpty)) {
      setState(() => _message = 'නම, ව්‍යාපාර නම සහ දුරකථන අංකය ඇතුළත් කරන්න.');
      return;
    }
    setState(() { _busy = true; _message = 'TECNO License Server සම්බන්ධ වෙමින්...'; });
    try {
      final service = Grade5LicenseService();
      final result = request
        ? await service.requestActivation(clientName: _name.text, businessName: _business.text,
          phone: _phone.text, email: _email.text, address: _address.text)
        : await service.refresh();
      if (!mounted) return;
      setState(() {
        _status = (result['status'] ?? result['license_status'] ?? 'UNKNOWN').toString();
        _message = (result['message'] ?? 'License status: ' + _status).toString();
      });
      final normalized = _status.toUpperCase();
      if (result['active'] == true || result['valid'] == true ||
          normalized == 'ACTIVE' || normalized == 'VALID') {
        widget.onActivated?.call();
      }
    } catch (e) {
      if (mounted) setState(() {
        _status = 'CONNECTION_ERROR';
        _message = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
  @override
  void dispose() {
    _name.dispose(); _business.dispose(); _phone.dispose(); _email.dispose(); _address.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: widget.gateMode ? null : AppBar(title: const Text('TECNO License V2')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      if (widget.gateMode) const Padding(
        padding: EdgeInsets.only(bottom: 12),
        child: Text('TECNO GRADE 5 MASTER', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold))),
      if (widget.gateMode) const Text('මෙම App එක භාවිතයට පෙර TECNO Universal License V2 Activation අවශ්‍යයි.'),
      if (widget.startupError != null) Card(child: Padding(
        padding: const EdgeInsets.all(10), child: Text('License server සම්බන්ධතාව පරීක්ෂා කරන්න: ' + widget.startupError!))),

      Card(child: ListTile(leading: const Icon(Icons.verified_user, color: Colors.blue),
        title: Text('License: ' + _status, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(_message))),
      TextField(controller: _name, decoration: const InputDecoration(labelText: 'Client Name')),
      TextField(controller: _business, decoration: const InputDecoration(labelText: 'Business Name')),
      TextField(controller: _phone, decoration: const InputDecoration(labelText: 'Phone')),
      TextField(controller: _email, decoration: const InputDecoration(labelText: 'Email (optional)')),
      TextField(controller: _address, decoration: const InputDecoration(labelText: 'Business Address (optional)')),
      const SizedBox(height: 16),
      FilledButton(onPressed: _busy ? null : () => _run(true),
        child: Text(_busy ? 'Please wait...' : 'Send Activation Request')),
      OutlinedButton(onPressed: _busy ? null : () => _run(false), child: const Text('Refresh License Status')),
      if (widget.gateMode) const Padding(
        padding: EdgeInsets.only(top: 10),
        child: Text('License approval ලැබෙන තුරු Dashboard එක විවෘත නොවේ.',
          style: TextStyle(fontSize: 12, color: Colors.black54))),
      const SizedBox(height: 12),
      const Text('Activation is completed only after approval in the TECNO Universal License Manager. No separate license database is created.',
        style: TextStyle(fontSize: 12, color: Colors.black54)),
    ]));
}
