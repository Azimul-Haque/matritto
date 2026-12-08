import 'dart:convert';
import 'dart:core';

import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _lmpKey = 'lmp_date';
  static const String _kicksKey = 'kick_logs';
  static const String _healthLogsKey = 'health_logs';
  static const String _bagChecklistKey = 'hospital_bag';
  static const String _emergencyKey = 'emergency_contacts';
  static const String _medicineDateKey = 'med_date';
  static const String _medicineStatusKey = 'med_status';

  // LMP তারিখ সেভ ও লোড
  static Future<void> saveLmpDate(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_lmpKey, date.toIso8601String());
  }

  static Future<DateTime?> getLmpDate() async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString(_lmpKey);
    if (str == null) return null;
    return DateTime.tryParse(str);
  }

  // দৈনিক ওষুধের চেকলিস্ট (প্রতিদিন অটো রিসেট হবে)
  static Future<Map<String, bool>> getTodayMedicines() async {
    final prefs = await SharedPreferences.getInstance();
    final todayStr = DateTime.now().toIso8601String().substring(0, 10);
    final savedDate = prefs.getString(_medicineDateKey);

    if (savedDate != todayStr) {
      final defaultMeds = {
        'ফলিক অ্যাসিড / আয়রন': false,
        'ক্যালসিয়াম ও ভিটামিন ডি': false,
        'পর্যাপ্ত পানি পান (৮-১০ গ্লাস)': false,
      };
      await prefs.setString(_medicineDateKey, todayStr);
      await prefs.setString(_medicineStatusKey, jsonEncode(defaultMeds));
      return defaultMeds;
    }

    final raw = prefs.getString(_medicineStatusKey);
    if (raw == null) return {};
    return Map<String, bool>.from(jsonDecode(raw));
  }

  static Future<void> saveTodayMedicines(Map<String, bool> meds) async {
    final prefs = await SharedPreferences.getInstance();
    final todayStr = DateTime.now().toIso8601String().substring(0, 10);
    await prefs.setString(_medicineDateKey, todayStr);
    await prefs.setString(_medicineStatusKey, jsonEncode(meds));
  }

  // কিক কাউন্টার লগ
  static Future<List<Map<String, dynamic>>> getKickLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_kicksKey);
    if (raw == null) return [];
    return List<Map<String, dynamic>>.from(jsonDecode(raw));
  }

  static Future<void> addKickLog(Map<String, dynamic> log) async {
    final logs = await getKickLogs();
    logs.insert(0, log);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kicksKey, jsonEncode(logs));
  }

  // ওজন, রক্তচাপ ও চেকআপ লগ
  static Future<List<Map<String, dynamic>>> getHealthLogs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_healthLogsKey);
    if (raw == null) return [];
    return List<Map<String, dynamic>>.from(jsonDecode(raw));
  }

  static Future<void> addHealthLog(Map<String, dynamic> log) async {
    final logs = await getHealthLogs();
    logs.insert(0, log);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_healthLogsKey, jsonEncode(logs));
  }

  // হাসপাতালের ব্যাগ চেকলিস্ট
  static Future<Map<String, bool>> getHospitalBag() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_bagChecklistKey);
    if (raw == null) {
      return {
        'মায়ের জাতীয় পরিচয়পত্র ও প্রেসক্রিপশন ফাইল': false,
        'মায়ের জন্য আরামদায়ক সুতির কাপড় ও ওড়না': false,
        'নবজাতকের জন্য নরম সুতির কাঁথা ও পোশাক': false,
        'নবজাতকের ডায়াপার ও ওয়াইপস': false,
        'স্যানিটারি প্যাড ও তোয়ালে': false,
        'মোবাইল চার্জার ও প্রয়োজনীয় নগদ টাকা': false,
      };
    }
    return Map<String, bool>.from(jsonDecode(raw));
  }

  static Future<void> saveHospitalBag(Map<String, bool> bag) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_bagChecklistKey, jsonEncode(bag));
  }

  // জরুরি যোগাযোগ নম্বর
  static Future<Map<String, String>> getEmergencyContacts() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_emergencyKey);
    if (raw == null) {
      return {
        'doctorName': 'ডা. গাইনি বিশেষজ্ঞ',
        'doctorPhone': '01700000000',
        'hospitalName': 'নিকটস্থ হাসপাতাল / ক্লিনিক',
        'hospitalPhone': '999',
      };
    }
    return Map<String, String>.from(jsonDecode(raw));
  }

  static Future<void> saveEmergencyContacts(
    Map<String, String> contacts,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_emergencyKey, jsonEncode(contacts));
  }
}
