import 'dart:async';
import 'dart:convert';
import 'dart:core';

import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  const StorageService._();

  static const String _lmpKey = 'lmp_date';
  static const String _kicksKey = 'kick_logs';
  static const String _healthLogsKey = 'health_logs';
  static const String _bagChecklistKey = 'hospital_bag';
  static const String _emergencyKey = 'emergency_contacts';

  // LMP তারিখ সেভ ও লোড
  static Future<void> saveLmpDate(DateTime date) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lmpKey, date.toIso8601String());
  }

  static Future<DateTime?> getLmpDate() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? str = prefs.getString(_lmpKey);
    if (str == null) return null;
    return DateTime.tryParse(str);
  }

  // কিক কাউন্টার লগ (যোগ ও ডিলিট)
  static Future<List<Map<String, dynamic>>> getKickLogs() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_kicksKey);
    if (raw == null || raw.isEmpty) return <Map<String, dynamic>>[];

    final dynamic decoded = jsonDecode(raw);
    if (decoded is! List) return <Map<String, dynamic>>[];

    return decoded
        .whereType<Map<dynamic, dynamic>>()
        .map((Map<dynamic, dynamic> item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static Future<void> addKickLog(Map<String, dynamic> log) async {
    final List<Map<String, dynamic>> logs = await getKickLogs();
    logs.insert(0, log);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kicksKey, jsonEncode(logs));
  }

  static Future<void> deleteKickLog(int index) async {
    final List<Map<String, dynamic>> logs = await getKickLogs();
    if (index >= 0 && index < logs.length) {
      logs.removeAt(index);
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kicksKey, jsonEncode(logs));
    }
  }

  // ওজন, রক্তচাপ ও চেকআপ লগ (যোগ, এডিট ও ডিলিট)
  static Future<List<Map<String, dynamic>>> getHealthLogs() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_healthLogsKey);
    if (raw == null || raw.isEmpty) return <Map<String, dynamic>>[];

    final dynamic decoded = jsonDecode(raw);
    if (decoded is! List) return <Map<String, dynamic>>[];

    return decoded
        .whereType<Map<dynamic, dynamic>>()
        .map((Map<dynamic, dynamic> item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static Future<void> addHealthLog(Map<String, dynamic> log) async {
    final List<Map<String, dynamic>> logs = await getHealthLogs();
    logs.insert(0, log);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_healthLogsKey, jsonEncode(logs));
  }

  static Future<void> updateHealthLog(
    int index,
    Map<String, dynamic> updatedLog,
  ) async {
    final List<Map<String, dynamic>> logs = await getHealthLogs();
    if (index >= 0 && index < logs.length) {
      logs[index] = updatedLog;
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_healthLogsKey, jsonEncode(logs));
    }
  }

  static Future<void> deleteHealthLog(int index) async {
    final List<Map<String, dynamic>> logs = await getHealthLogs();
    if (index >= 0 && index < logs.length) {
      logs.removeAt(index);
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_healthLogsKey, jsonEncode(logs));
    }
  }

  // হাসপাতালের ব্যাগ চেকলিস্ট
  static Future<Map<String, bool>> getHospitalBag() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_bagChecklistKey);
    if (raw == null || raw.isEmpty) {
      return <String, bool>{
        'মায়ের জাতীয় পরিচয়পত্র ও প্রেসক্রিপশন ফাইল': false,
        'মায়ের জন্য আরামদায়ক সুতির কাপড় ও ওড়না': false,
        'নবজাতকের জন্য নরম সুতির কাঁথা ও পোশাক': false,
        'নবজাতকের ডায়াপার ও ওয়াইপস': false,
        'স্যানিটারি প্যাড ও তোয়ালে': false,
        'মোবাইল চার্জার ও প্রয়োজনীয় নগদ টাকা': false,
      };
    }
    final dynamic decoded = jsonDecode(raw);
    if (decoded is! Map) return <String, bool>{};
    return decoded.map(
      (dynamic k, dynamic v) => MapEntry<String, bool>(k.toString(), v == true),
    );
  }

  static Future<void> saveHospitalBag(Map<String, bool> bag) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_bagChecklistKey, jsonEncode(bag));
  }

  // জরুরি যোগাযোগ নম্বর
  static Future<Map<String, String>> getEmergencyContacts() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_emergencyKey);
    if (raw == null || raw.isEmpty) {
      return <String, String>{
        'doctorName': 'ডা. গাইনি বিশেষজ্ঞ',
        'doctorPhone': '01700000000',
        'hospitalName': 'নিকটস্থ হাসপাতাল / ক্লিনিক',
        'hospitalPhone': '999',
      };
    }
    final dynamic decoded = jsonDecode(raw);
    if (decoded is! Map) return <String, String>{};
    return decoded.map(
      (dynamic k, dynamic v) =>
          MapEntry<String, String>(k.toString(), v?.toString() ?? ''),
    );
  }

  static Future<void> saveEmergencyContacts(
    Map<String, String> contacts,
  ) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_emergencyKey, jsonEncode(contacts));
  }
}
