import 'package:flutter/material.dart';

import '../services/data_service.dart';
import '../theme/app_theme.dart';
import '../utils/bangla_helper.dart';

class NotificationsScreen extends StatelessWidget {
  final DateTime lmpDate;
  final int currentWeek;

  const NotificationsScreen({
    super.key,
    required this.lmpDate,
    required this.currentWeek,
  });

  @override
  Widget build(BuildContext context) {
    final milestones = DataService.milestones;

    final activeList = milestones
        .where((m) => (m['week'] as int) <= currentWeek)
        .toList()
        .reversed
        .toList();

    final upcomingList = milestones
        .where((m) => (m['week'] as int) > currentWeek)
        .toList();

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.navySubtleGradient,
          ),
        ),
        title: const Text(
          'গুরুত্বপূর্ণ নোটিফিকেশন',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (activeList.isNotEmpty) ...[
            const Text(
              'চলতি ও সাম্প্রতিক বার্তা',
              style: TextStyle(
                color: AppTheme.navy,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            ...activeList.map((item) {
              final bool isThisWeek = item['week'] == currentWeek;
              final DateTime alertDate = lmpDate.add(
                Duration(days: (item['day'] as int) - 1),
              );

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isThisWeek ? AppTheme.pinkSoft : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isThisWeek ? AppTheme.pink : const Color(0xFFE2E8F0),
                    width: isThisWeek ? 1.5 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isThisWeek ? AppTheme.pink : AppTheme.navy,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${BanglaHelper.toBanglaNumber(item['week'])}তম সপ্তাহ • ${item['category']}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          BanglaHelper.formatBanglaDate(alertDate),
                          style: const TextStyle(
                            color: Colors.blueGrey,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      item['title'] ?? '',
                      style: const TextStyle(
                        color: AppTheme.navy,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item['body'] ?? '',
                      style: const TextStyle(fontSize: 15),
                    ),
                  ],
                ),
              );
            }),
          ],
          if (upcomingList.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text(
              'আসন্ন মাইলস্টোন রিমাইন্ডার',
              style: TextStyle(
                color: Colors.blueGrey,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            ...upcomingList.map((item) {
              final DateTime alertDate = lmpDate.add(
                Duration(days: (item['day'] as int) - 1),
              );
              return Card(
                elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppTheme.navy.withValues(alpha: 0.08),
                    child: const Icon(
                      Icons.notifications_none,
                      color: AppTheme.navy,
                    ),
                  ),
                  title: Text(
                    item['title'] ?? '',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15.5,
                    ),
                  ),
                  subtitle: Text(
                    '${BanglaHelper.toBanglaNumber(item['week'])}তম সপ্তাহ (${BanglaHelper.formatBanglaDate(alertDate)})',
                    style: const TextStyle(fontSize: 13.5),
                  ),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}
