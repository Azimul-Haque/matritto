import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/notification_service.dart';
import '../services/storage_service.dart';
import '../utils/bangla_helper.dart';
import 'checklist_emergency_screen.dart';
import 'health_log_screen.dart';
import 'kick_counter_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime? _lmpDate;
  List<dynamic> _weeksData = [];
  Map<String, bool> _todayMeds = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initAppData();
  }

  Future<void> _initAppData() async {
    final jsonString = await rootBundle.loadString('assets/data/weeks_bn.json');
    final decoded = jsonDecode(jsonString) as List<dynamic>;
    final savedLmp = await StorageService.getLmpDate();
    final meds = await StorageService().getTodayMedicines();

    setState(() {
      _weeksData = decoded;
      _lmpDate = savedLmp;
      _todayMeds = meds;
      _isLoading = false;
    });
  }

  Future<void> _pickLmpDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _lmpDate ?? now.subtract(const Duration(days: 60)),
      firstDate: now.subtract(const Duration(days: 290)),
      lastDate: now,
      helpText: 'শেষ মাসিকের প্রথম দিন নির্বাচন করুন',
    );

    if (picked != null) {
      await StorageService.saveLmpDate(picked);
      // প্রথমবার তারিখ সেট করলে রাত ৯টায় রিমাইন্ডার চালু হবে
      await NotificationService.scheduleDailyReminder(hour: 21, minute: 0);
      setState(() => _lmpDate = picked);
    }
  }

  Map<String, dynamic> _getWeekInfo(int currentWeek) {
    if (_weeksData.isEmpty) {
      return {
        'size_comparison': 'সুস্থভাবে বেড়ে উঠছে',
        'length': 'তথ্য লোড হচ্ছে',
        'weight': 'তথ্য লোড হচ্ছে',
        'baby_update': 'শিশুর নিয়মিত বিকাশ ঘটছে।',
        'mom_tip': 'পুষ্টিকর খাবার খান ও পর্যাপ্ত বিশ্রাম নিন।',
      };
    }
    // বর্তমান সপ্তাহ বা তার নিকটতম পূর্ববর্তী সপ্তাহের ডাটা খুঁজে বের করা
    Map<String, dynamic> selected = _weeksData.first;
    for (var item in _weeksData) {
      if ((item['week'] as int) <= currentWeek) {
        selected = item;
      }
    }
    return selected;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // প্রথমবার অ্যাপ খুললে তারিখ সেট করার স্ক্রিন
    if (_lmpDate == null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.favorite, size: 72, color: Colors.pink.shade400),
                const SizedBox(height: 16),
                const Text(
                  'মা ও শিশু ট্র্যাকারে স্বাগতম',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                const Text(
                  'শুরু করতে শেষ মাসিকের প্রথম দিন (LMP) নির্বাচন করুন। অ্যাপটি স্বয়ংক্রিয়ভাবে সপ্তাহ ও সম্ভাব্য প্রসবের তারিখ হিসাব করবে।',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _pickLmpDate,
                  icon: const Icon(Icons.calendar_today),
                  label: const Text('তারিখ নির্বাচন করুন'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final progress = BanglaHelper.calculatePregnancyProgress(_lmpDate!);
    final edd = BanglaHelper.calculateEDD(_lmpDate!);
    final int currentWeek = progress['weeks'];
    final int currentDay = progress['days'];
    final int remainingDays = progress['remainingDays'];
    final weekInfo = _getWeekInfo(currentWeek);

    return Scaffold(
      appBar: AppBar(
        title: const Text('মা ও শিশু ট্র্যাকার'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            tooltip: 'তারিখ পরিবর্তন করুন',
            onPressed: _pickLmpDate,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _initAppData,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ১. মূল প্রোগ্রেস কার্ড
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.pink.shade400, Colors.pink.shade600],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    progress['trimester'],
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${BanglaHelper.toBanglaNumber(currentWeek)}তম সপ্তাহ, ${BanglaHelper.toBanglaNumber(currentDay)}য় দিন',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: progress['progress'],
                    backgroundColor: Colors.white24,
                    color: Colors.white,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'বাকি আছে: ${BanglaHelper.toBanglaNumber(remainingDays)} দিন',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        'সম্ভাব্য তারিখ: ${BanglaHelper.formatBanglaDate(edd)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // ২. শিশুর আকার ও সপ্তাহের আপডেট কার্ড
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Colors.pink.shade50,
                          child: const Icon(
                            Icons.child_friendly,
                            color: Colors.pink,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'শিশুর বর্তমান আকার',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                weekInfo['size_comparison'],
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Chip(label: Text('দৈর্ঘ্য: ${weekInfo['length']}')),
                        const SizedBox(width: 8),
                        Chip(label: Text('ওজন: ${weekInfo['weight']}')),
                      ],
                    ),
                    const Divider(height: 20),
                    Text(
                      'শিশুর বিকাশ: ${weekInfo['baby_update']}',
                      style: const TextStyle(fontSize: 15),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade50,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'মায়ের জন্য পরামর্শ: ${weekInfo['mom_tip']}',
                        style: TextStyle(
                          color: Colors.brown.shade800,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ৩. কুইক অ্যাকশন বাটনসমূহ
            Row(
              children: [
                Expanded(
                  child: _ActionTile(
                    icon: Icons.touch_app,
                    label: 'নড়াচড়া গণনা',
                    color: Colors.purple,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const KickCounterScreen(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ActionTile(
                    icon: Icons.monitor_weight,
                    label: 'চেকআপ লগ',
                    color: Colors.teal,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const HealthLogScreen(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _ActionTile(
                    icon: Icons.emergency,
                    label: 'জরুরি ও ব্যাগ',
                    color: Colors.red,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ChecklistEmergencyScreen(),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // ৪. প্রতিদিনের ওষুধ ও পানি পানের চেকলিস্ট
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'আজকের যত্ন ও ওষুধ (রাত ৯টায় রিমাইন্ডার)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ..._todayMeds.keys.map((med) {
                      return CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(med),
                        value: _todayMeds[med],
                        activeColor: Colors.pink,
                        onChanged: (val) async {
                          setState(() => _todayMeds[med] = val ?? false);
                          await StorageService.saveTodayMedicines(_todayMeds);
                        },
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
