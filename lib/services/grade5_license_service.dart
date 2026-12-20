import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class Grade5LicenseService {
  static const projectCode = 'TECNO_GRADE_5_MASTER';
  static const projectUrl = 'https://phspkksiwjkxxmpgzvbu.supabase.co';
  static const publishableKey = 'sb_publishable_gLvx6rmvtWD12OVBkhGaug_fsCZu9z4';
  static const appVersion = '0.2.0';
  static String get platform => Platform.isAndroid ? 'ANDROID' : 'WINDOWS';

  Future<String> _randomToken(int bytes) async {
    final random = Random.secure();
    final values = List<int>.generate(bytes, (_) => random.nextInt(256));
    return base64UrlEncode(values).replaceAll('=', '');
  }

  Future<Map<String, String>> identity() async {
    final prefs = await SharedPreferences.getInstance();
    var deviceId = prefs.getString('g5_device_id');
    var installToken = prefs.getString('g5_installation_token');
    deviceId ??= 'g5-' + await _randomToken(18);
    installToken ??= await _randomToken(48);
    await prefs.setString('g5_device_id', deviceId);
    await prefs.setString('g5_installation_token', installToken);
    return {'device_id': deviceId, 'installation_token': installToken};
  }

  Future<Map<String, dynamic>> _call(Map<String, dynamic> profile) async {
    final id = await identity();
    final response = await http.post(
      Uri.parse(projectUrl + '/functions/v1/tecno-license'),
      headers: {'Content-Type': 'application/json', 'apikey': publishableKey},
      body: jsonEncode({
        'action': 'check', 'project_code': projectCode, ...id,
        'platform': platform, 'app_version': appVersion,
        'client_name': profile['client_name'] ?? '',
        'business_name': profile['business_name'] ?? '',
        'phone': profile['phone'] ?? '',
        'email': profile['email'] ?? '',
        'business_address': profile['business_address'] ?? '',
        'contact_person': profile['contact_person'] ?? '',
      }),
    ).timeout(const Duration(seconds: 25));
    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) {
      decoded['http_status'] = response.statusCode;
      return decoded;
    }
    throw Exception('Unexpected license server response.');
  }

  Future<Map<String, dynamic>> requestActivation({
    required String clientName, required String businessName, required String phone,
    String email = '', String address = '',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final profile = <String, String>{
      'client_name': clientName.trim(), 'business_name': businessName.trim(),
      'phone': phone.trim(), 'email': email.trim(), 'business_address': address.trim(),
      'contact_person': clientName.trim(),
    };
    for (final entry in profile.entries) {
      await prefs.setString('g5_' + entry.key, entry.value);
    }
    return _call(profile);
  }

  Future<Map<String, dynamic>> refresh() async {
    final prefs = await SharedPreferences.getInstance();
    final profile = <String, String>{};
    for (final key in ['client_name','business_name','phone','email','business_address','contact_person']) {
      profile[key] = prefs.getString('g5_' + key) ?? '';
    }
    return _call(profile);
  }

  Future<Map<String, String>> savedProfile() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'client_name': prefs.getString('g5_client_name') ?? '',
      'business_name': prefs.getString('g5_business_name') ?? '',
      'phone': prefs.getString('g5_phone') ?? '',
      'email': prefs.getString('g5_email') ?? '',
      'business_address': prefs.getString('g5_business_address') ?? '',
    };
  }
}
