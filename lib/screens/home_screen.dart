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

  // রয়্যাল নেভি ব্লু ও পিংক কালার প্যালেট
  static const Color _royalNavyDark = Color(0xFF172554);
  static const Color _royalNavy = Color(0xFF1E3A8A);
  static const Color _royalBlue = Color(0xFF2563EB);
  static const Color _pink = Color(0xFFEC4899);
  static const Color _rosePink = Color(0xFFF43F5E);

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
                  padding: const EdgeInsets.all(24),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [_royalNavy, _pink],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.favorite_rounded,
                    size: 58,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'মাতৃত্বে স্বাগতম',
                  style: TextStyle(
                    color: _royalNavy,
                    fontSize: 27,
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
                      horizontal: 26,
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

    final List<Widget> pages = [
      _buildDashboardBody(),
      const KickCounterScreen(),
      const HealthLogScreen(),
      const ChecklistEmergencyScreen(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FB),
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
        // রয়্যাল নেভি ব্লু গ্রেডিয়েন্ট অ্যাপবার + নোটিফিকেশন বাটন
        SliverAppBar(
          pinned: true,
          backgroundColor: _royalNavy,
          foregroundColor: Colors.white,
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [_royalNavyDark, _royalNavy, _royalBlue],
              ),
            ),
          ),
          title: const Row(
            children: [
              Icon(Icons.favorite_rounded, color: Color(0xFFF472B6), size: 24),
              SizedBox(width: 8),
              Text(
                'মাতৃত্ব',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 21),
              ),
            ],
          ),
          actions: [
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
              // ১. রয়্যাল নেভি + পিংক গ্রেডিয়েন্ট প্রোগ্রেস ও EDD কার্ড
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [_royalNavy, _royalBlue, Color(0xFF9D174D)],
                    stops: [0.0, 0.62, 1.0],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: _royalNavy.withValues(alpha: 0.25),
                      blurRadius: 16,
                      offset: const Offset(0, 7),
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
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Text(
                            progress['trimester'],
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _pink.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            '${BanglaHelper.toBanglaNumber(todayDayNumber)}তম দিন',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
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
                        backgroundColor: Colors.white24,
                        color: const Color(0xFFF9A8D4),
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
                        color: Colors.black.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.event_available_rounded,
                                color: Color(0xFFFBCFE8),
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
                              color: Color(0xFFFBCFE8),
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

              // ২. হাই-প্রায়োরিটি কার্ড: শিশুর বর্তমান আকার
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
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Colors.white, Color(0xFFFDF2F8)],
                    ),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: const Color(0xFFF9A8D4),
                      width: 1.6,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _pink.withValues(alpha: 0.1),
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
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [_pink, _rosePink],
                              ),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: _pink.withValues(alpha: 0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.child_friendly_rounded,
                              color: Colors.white,
                              size: 34,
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
                                    color: _royalNavy,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  weekInfo['size_comparison'] ?? '',
                                  style: const TextStyle(
                                    color: _royalNavyDark,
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
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: const Color(0xFFFBCFE8),
                              ),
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
                                vertical: 9,
                                horizontal: 12,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFE2E8F0),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.straighten_rounded,
                                    size: 16,
                                    color: _royalNavy,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      'দৈর্ঘ্য: ${weekInfo['length']}',
                                      style: const TextStyle(
                                        color: _royalNavyDark,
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
                                vertical: 9,
                                horizontal: 12,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFE2E8F0),
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.scale_rounded,
                                    size: 16,
                                    color: _royalNavy,
                                  ),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      'ওজন: ${weekInfo['weight']}',
                                      style: const TextStyle(
                                        color: _royalNavyDark,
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

              // ৩. আজকের পরামর্শ কার্ড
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
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Colors.white, Color(0xFFEFF6FF)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFBFDBFE)),
                    boxShadow: [
                      BoxShadow(
                        color: _royalNavy.withValues(alpha: 0.06),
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
                                padding: const EdgeInsets.all(9),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [_royalNavy, _royalBlue],
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.lightbulb_rounded,
                                  color: Colors.white,
                                  size: 19,
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Text(
                                'আজকের পরামর্শ',
                                style: TextStyle(
                                  color: _royalNavy,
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
                              border: Border.all(
                                color: const Color(0xFFFBCFE8),
                              ),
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
                          color: _royalNavyDark,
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
                          color: Color(0xFF334155),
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
                              color: _royalNavy,
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            color: _royalNavy,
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
