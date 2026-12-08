import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/notification_service.dart';
import '../services/storage_service.dart';
import '../utils/bangla_helper.dart';
import 'checklist_emergency_screen.dart';
import 'daily_advice_screen.dart';
import 'fetal_development_screen.dart';
import 'health_log_screen.dart';
import 'kick_counter_screen.dart';
import 'notifications_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedTabIndex = 0;
  DateTime? _lmpDate;
  List<dynamic> _weeksData = [];
  List<dynamic> _dailyAdviceData = [];
  List<dynamic> _milestonesData = [];
  bool _isLoading = true;

  static const Color _navy = Color(0xFF0F172A);
  static const Color _navyLight = Color(0xFF1E293B);
  static const Color _pink = Color(0xFFEC4899);

  @override
  void initState() {
    super.initState();
    _initAppData();
  }

  Future<void> _initAppData() async {
    final weeksRaw = await rootBundle.loadString('assets/data/weeks_bn.json');
    final adviceRaw = await rootBundle.loadString(
      'assets/data/daily_advice_bn.json',
    );
    final milestoneRaw = await rootBundle.loadString(
      'assets/data/milestone_notifications_bn.json',
    );

    final savedLmp = await StorageService.getLmpDate();

    setState(() {
      _weeksData = jsonDecode(weeksRaw) as List<dynamic>;
      _dailyAdviceData = jsonDecode(adviceRaw) as List<dynamic>;
      _milestonesData = jsonDecode(milestoneRaw) as List<dynamic>;
      _lmpDate = savedLmp;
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
      await NotificationService.schedulePregnancyNotifications(picked);
      setState(() => _lmpDate = picked);
    }
  }

  Map<String, dynamic> _getWeekInfo(int currentWeek) {
    if (_weeksData.isEmpty) {
      return {
        'size_comparison': 'সুস্থভাবে বেড়ে উঠছে',
        'length': '-',
        'weight': '-',
      };
    }
    return _weeksData.firstWhere(
      (item) => item['week'] == currentWeek,
      orElse: () => _weeksData.first,
    );
  }

  Map<String, dynamic> _getTodayAdvice(int dayNumber) {
    if (_dailyAdviceData.isEmpty) {
      return {
        'caption': 'সুস্থ ও আনন্দময় দিন কাটান',
        'description': 'পর্যাপ্ত পানি পান করুন এবং নিয়মিত বিশ্রাম নিন।',
      };
    }
    return _dailyAdviceData.firstWhere(
      (item) => item['day'] == dayNumber,
      orElse: () => _dailyAdviceData.first,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // প্রথমবার অ্যাপ খুললে তারিখ সেট করার ওয়েলকাম স্ক্রিন
    if (_lmpDate == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: const BoxDecoration(
                    color: Color(0xFFFDF2F8),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.favorite_rounded,
                    size: 64,
                    color: _pink,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'মাতৃত্বে স্বাগতম',
                  style: TextStyle(
                    color: _navy,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'শুরু করতে শেষ মাসিকের প্রথম দিন (LMP) নির্বাচন করুন। অ্যাপটি স্বয়ংক্রিয়ভাবে সপ্তাহ, দিন ও সম্ভাব্য প্রসবের তারিখ হিসাব করবে।',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF475569),
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 28),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: _pink,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _pickLmpDate,
                  icon: const Icon(Icons.calendar_month_rounded),
                  label: const Text(
                    'তারিখ নির্বাচন করুন',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // বটম নেভিগেশন ট্যাব অনুযায়ী পেজ দেখানো
    final List<Widget> pages = [
      _buildDashboardBody(),
      const KickCounterScreen(),
      const HealthLogScreen(),
      const ChecklistEmergencyScreen(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: pages[_selectedTabIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTabIndex,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFFCE7F3),
        elevation: 8,
        onDestinationSelected: (idx) => setState(() => _selectedTabIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: _pink),
            label: 'হোম',
          ),
          NavigationDestination(
            icon: Icon(Icons.touch_app_outlined),
            selectedIcon: Icon(Icons.touch_app_rounded, color: _pink),
            label: 'নড়াচড়া',
          ),
          NavigationDestination(
            icon: Icon(Icons.monitor_heart_outlined),
            selectedIcon: Icon(Icons.monitor_heart_rounded, color: _pink),
            label: 'চেকআপ',
          ),
          NavigationDestination(
            icon: Icon(Icons.medical_services_outlined),
            selectedIcon: Icon(Icons.medical_services_rounded, color: _pink),
            label: 'জরুরি ও ব্যাগ',
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardBody() {
    final progress = BanglaHelper.calculatePregnancyProgress(_lmpDate!);
    final edd = BanglaHelper.calculateEDD(_lmpDate!);
    final int currentWeek = (progress['weeks'] as int).clamp(1, 40);
    final int currentDay = progress['days'];
    final int remainingDays = progress['remainingDays'];
    final int todayDayNumber = ((progress['totalDays'] as int) + 1).clamp(
      1,
      280,
    );

    final weekInfo = _getWeekInfo(currentWeek);
    final todayAdvice = _getTodayAdvice(todayDayNumber);

    final bool hasThisWeekNotice = _milestonesData.any(
      (m) => m['week'] == currentWeek,
    );

    return CustomScrollView(
      slivers: [
        // পরিচ্ছন্ন নেভি ব্লু অ্যাপবার + নোটিফিকেশন বাটন
        SliverAppBar(
          pinned: true,
          backgroundColor: _navy,
          foregroundColor: Colors.white,
          title: const Row(
            children: [
              Icon(Icons.favorite_rounded, color: _pink, size: 24),
              SizedBox(width: 8),
              Text(
                'মাতৃত্ব',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 21),
              ),
            ],
          ),
          actions: [
            // নোটিফিকেশন বেল বাটন (চলতি সপ্তাহের নোটিশ থাকলে গোলাপি ডট দেখাবে)
            Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.notifications_rounded),
                  tooltip: 'গুরুত্বপূর্ণ নোটিফিকেশন',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => NotificationsScreen(
                          lmpDate: _lmpDate!,
                          currentWeek: currentWeek,
                        ),
                      ),
                    );
                  },
                ),
                if (hasThisWeekNotice)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: const BoxDecoration(
                        color: _pink,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.calendar_month_rounded),
              tooltip: 'তারিখ পরিবর্তন করুন',
              onPressed: _pickLmpDate,
            ),
            const SizedBox(width: 4),
          ],
        ),

        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              // ১. ত্রৈমাসিক, সপ্তাহ, দিন ও EDD কার্ড (Navy + Pink প্রেজেন্টেশন)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [_navy, _navyLight],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: _navy.withValues(alpha: 0.2),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: _pink.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: _pink.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Text(
                            progress['trimester'],
                            style: const TextStyle(
                              color: Color(0xFFF9A8D4),
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          '${BanglaHelper.toBanglaNumber(todayDayNumber)}তম দিন',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '${BanglaHelper.toBanglaNumber(currentWeek)}তম সপ্তাহ, ${BanglaHelper.toBanglaNumber(currentDay)}য় দিন',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: progress['progress'],
                        backgroundColor: Colors.white12,
                        color: _pink,
                        minHeight: 9,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.event_available_rounded,
                                color: Color(0xFFF472B6),
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'সম্ভাব্য তারিখ: ${BanglaHelper.formatBanglaDate(edd)}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            'বাকি ${BanglaHelper.toBanglaNumber(remainingDays)} দিন',
                            style: const TextStyle(
                              color: Color(0xFFF9A8D4),
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // ২. হাই-প্রায়োরিটি কার্ড: শিশুর বর্তমান আকার (ক্লিক করলে "গর্ভস্থ শিশুর বিকাশ" খুলবে)
              InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FetalDevelopmentScreen(
                        weeksData: _weeksData,
                        initialWeek: currentWeek,
                        todayPregnancyDay: todayDayNumber,
                      ),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: const Color(0xFFFBCFE8),
                      width: 1.8,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _pink.withValues(alpha: 0.08),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFDF2F8), Color(0xFFFCE7F3)],
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(
                              Icons.child_friendly_rounded,
                              color: _pink,
                              size: 36,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'শিশুর বর্তমান আকার',
                                  style: TextStyle(
                                    color: Colors.blueGrey,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  weekInfo['size_comparison'] ?? '',
                                  style: const TextStyle(
                                    color: _navy,
                                    fontSize: 19,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: _pink,
                              size: 16,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 8,
                                horizontal: 12,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.straighten_rounded,
                                    size: 16,
                                    color: _navy,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      'দৈর্ঘ্য: ${weekInfo['length']}',
                                      style: const TextStyle(
                                        color: _navy,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 8,
                                horizontal: 12,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.scale_rounded,
                                    size: 16,
                                    color: _navy,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      'ওজন: ${weekInfo['weight']}',
                                      style: const TextStyle(
                                        color: _navy,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            'বিস্তারিত বিকাশ ও মায়ের পরামর্শ দেখুন',
                            style: TextStyle(
                              color: _pink,
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(
                            Icons.arrow_right_alt_rounded,
                            color: _pink,
                            size: 18,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // ৩. আজকের পরামর্শ কার্ড (ক্লিক করলে ২৮০ দিনের বিস্তারিত পরামর্শ খুলবে)
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DailyAdviceScreen(
                        dailyAdviceList: _dailyAdviceData,
                        todayDayNumber: todayDayNumber,
                      ),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    boxShadow: [
                      BoxShadow(
                        color: _navy.withValues(alpha: 0.04),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: _navy.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.lightbulb_rounded,
                                  color: _navy,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Text(
                                'আজকের পরামর্শ',
                                style: TextStyle(
                                  color: _navy,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFDF2F8),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'দিন ${BanglaHelper.toBanglaNumber(todayDayNumber)}',
                              style: const TextStyle(
                                color: _pink,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        todayAdvice['caption'] ?? '',
                        style: const TextStyle(
                          color: _navy,
                          fontSize: 16.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        todayAdvice['description'] ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF475569),
                          fontSize: 14,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            'সম্পূর্ণ পড়ুন ও অন্য দিনের পরামর্শ দেখুন',
                            style: TextStyle(
                              color: _navy,
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: _navy,
                            size: 13,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }
}
