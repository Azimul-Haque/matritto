import 'package:flutter/material.dart';

import '../services/data_service.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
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
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initAppData();
  }

  Future<void> _initAppData() async {
    await Future.wait([
      DataService.preloadAll(),
      StorageService.getLmpDate().then((date) => _lmpDate = date),
    ]);
    if (mounted) {
      setState(() => _isLoading = false);
    }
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

  void _showDeveloperCreditSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                color: AppTheme.pinkSoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.favorite_rounded,
                color: AppTheme.pink,
                size: 32,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'মাতৃত্ব (Matritto)',
              style: TextStyle(
                color: AppTheme.navy,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text(
              'সংস্করণ ১.০.০',
              style: TextStyle(color: Colors.blueGrey, fontSize: 13.5),
            ),
            const Divider(height: 24),
            const Text(
              'পরিকল্পনা ও উন্নয়নে',
              style: TextStyle(color: Colors.blueGrey, fontSize: 13.5),
            ),
            const SizedBox(height: 4),
            const Text(
              'এ. এইচ. এম. আজিমুল হক',
              style: TextStyle(
                color: AppTheme.navy,
                fontSize: 18.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            const Text(
              'bsse0519@iit.du.ac.bd',
              style: TextStyle(color: Color(0xFF475569), fontSize: 14),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.navySoftWhite,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'ভালোবাসা ও যত্নে নির্মিত ব্যক্তিগত মাতৃত্বকালীন সহায়ক অ্যাপ।',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.navy,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_lmpDate == null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: const BoxDecoration(
                    color: AppTheme.navy,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.favorite_rounded,
                    size: 56,
                    color: AppTheme.pink,
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'মাতৃত্বে স্বাগতম',
                  style: TextStyle(
                    color: AppTheme.navy,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'শুরু করতে শেষ মাসিকের প্রথম দিন (LMP) নির্বাচন করুন। অ্যাপটি স্বয়ংক্রিয়ভাবে সপ্তাহ, দিন ও সম্ভাব্য প্রসবের তারিখ হিসাব করবে।',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Color(0xFF475569), fontSize: 16),
                ),
                const SizedBox(height: 28),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.navy,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 26,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: _pickLmpDate,
                  icon: const Icon(
                    Icons.calendar_month_rounded,
                    color: Colors.white,
                  ),
                  label: const Text(
                    'তারিখ নির্বাচন করুন',
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.bold,
                    ),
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
            selectedIcon: Icon(Icons.home_rounded, color: AppTheme.pink),
            label: 'হোম',
          ),
          NavigationDestination(
            icon: Icon(Icons.touch_app_outlined),
            selectedIcon: Icon(Icons.touch_app_rounded, color: AppTheme.pink),
            label: 'নড়াচড়া',
          ),
          NavigationDestination(
            icon: Icon(Icons.monitor_heart_outlined),
            selectedIcon: Icon(
              Icons.monitor_heart_rounded,
              color: AppTheme.pink,
            ),
            label: 'চেকআপ',
          ),
          NavigationDestination(
            icon: Icon(Icons.medical_services_outlined),
            selectedIcon: Icon(
              Icons.medical_services_rounded,
              color: AppTheme.pink,
            ),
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

    final weekInfo = DataService.getWeekData(currentWeek);
    final todayAdvice = DataService.getAdviceForDay(todayDayNumber);
    final bool hasThisWeekNotice = DataService.milestones.any(
      (m) => m['week'] == currentWeek,
    );

    return SingleChildScrollView(
      child: Column(
        children: [
          // ১. টপ বার ও ট্রাইমেস্টার কার্ড একীভূত মার্জড হেডার (নিচে রাউন্ড শেপ, কোনো আউটার প্যাডিং নেই)
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: AppTheme.heroHeaderGradient,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(30),
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.navy.withValues(alpha: 0.14),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 12, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // টপ অ্যাপবার অংশ (অ্যাপের নাম + ইনফো + নোটিফিকেশন + ক্যালেন্ডার)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.favorite_rounded,
                              color: Color(0xFFF9A8D4),
                              size: 24,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'মাতৃত্ব',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 22,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.info_outline_rounded,
                                color: Colors.white,
                              ),
                              tooltip: 'অ্যাপ ও ডেভেলপার পরিচিতি',
                              onPressed: _showDeveloperCreditSheet,
                            ),
                            Stack(
                              alignment: Alignment.center,
                              children: [
                                IconButton(
                                  icon: const Icon(
                                    Icons.notifications_rounded,
                                    color: Colors.white,
                                  ),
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
                                    top: 11,
                                    right: 11,
                                    child: Container(
                                      width: 9,
                                      height: 9,
                                      decoration: const BoxDecoration(
                                        color: AppTheme.pink,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.calendar_month_rounded,
                                color: Colors.white,
                              ),
                              tooltip: 'তারিখ পরিবর্তন করুন',
                              onPressed: _pickLmpDate,
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // ট্রাইমেস্টার ব্যাজ ও আজকের দিন সংখ্যা
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              progress['trimester'],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 11,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              '${BanglaHelper.toBanglaNumber(todayDayNumber)}তম দিন',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // চলতি সপ্তাহ ও দিন
                    Text(
                      '${BanglaHelper.toBanglaNumber(currentWeek)}তম সপ্তাহ, ${BanglaHelper.toBanglaNumber(currentDay)}য় দিন',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // প্রোগ্রেস বার
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: progress['progress'],
                          backgroundColor: Colors.white.withValues(alpha: 0.35),
                          color: AppTheme.pink,
                          minHeight: 8,
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // নিচের সাদার দিকে ফেইড অংশে EDD ও বাকি দিনের পরিষ্কার কার্ড
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.13),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.18),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.event_available_rounded,
                                  color: Color(0xFFF9A8D4),
                                  size: 18,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'সম্ভাব্য তারিখ: ${BanglaHelper.formatBanglaDate(edd)}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              'বাকি ${BanglaHelper.toBanglaNumber(remainingDays)} দিন',
                              style: const TextStyle(
                                color: Color(0xFFF9A8D4),
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ২. নিচের বডি সেকশন (শিশুর বর্তমান আকার + আজকের পরামর্শ)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // হাই-প্রায়োরিটি কার্ড: শিশুর বর্তমান আকার
                InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FetalDevelopmentScreen(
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
                        colors: [Colors.white, AppTheme.pinkSoft],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppTheme.pinkBorder,
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.pink.withValues(alpha: 0.08),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(13),
                              decoration: BoxDecoration(
                                color: AppTheme.pink,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: const Icon(
                                Icons.child_friendly_rounded,
                                color: Colors.white,
                                size: 32,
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
                                      color: AppTheme.navy,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    weekInfo['size_comparison'] ?? '',
                                    style: const TextStyle(
                                      color: AppTheme.navy,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: AppTheme.pink,
                              size: 17,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _MiniInfoChip(
                                icon: Icons.straighten_rounded,
                                text: 'দৈর্ঘ্য: ${weekInfo['length']}',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _MiniInfoChip(
                                icon: Icons.scale_rounded,
                                text: 'ওজন: ${weekInfo['weight']}',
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
                                color: AppTheme.pink,
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(
                              Icons.arrow_right_alt_rounded,
                              color: AppTheme.pink,
                              size: 19,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // আজকের পরামর্শ কার্ড
                InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            DailyAdviceScreen(todayDayNumber: todayDayNumber),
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
                          color: AppTheme.navy.withValues(alpha: 0.05),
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
                                    color: AppTheme.navy,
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
                                    color: AppTheme.navy,
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.pinkSoft,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: AppTheme.pinkBorder),
                              ),
                              child: Text(
                                'দিন ${BanglaHelper.toBanglaNumber(todayDayNumber)}',
                                style: const TextStyle(
                                  color: AppTheme.pink,
                                  fontSize: 13,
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
                            color: AppTheme.navy,
                            fontSize: 17.5,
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
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              'সম্পূর্ণ পড়ুন ও অন্য দিনের পরামর্শ দেখুন',
                              style: TextStyle(
                                color: AppTheme.navy,
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 4),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              color: AppTheme.navy,
                              size: 13,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniInfoChip extends StatelessWidget {
  final IconData icon;
  final String text;

  const _MiniInfoChip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppTheme.navy),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              style: const TextStyle(
                color: AppTheme.navy,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
