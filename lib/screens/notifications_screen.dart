import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/bangla_helper.dart';

class NotificationsScreen extends StatefulWidget {
  final DateTime lmpDate;
  final int currentWeek;

  const NotificationsScreen({
    super.key,
    required this.lmpDate,
    required this.currentWeek,
  });

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<dynamic> _milestones = [];
  bool _loading = true;

  static const Color _navy = Color(0xFF0F172A);
  static const Color _pink = Color(0xFFEC4899);

  @override
  void initState() {
    super.initState();
    _loadMilestones();
  }

  Future<void> _loadMilestones() async {
    final raw = await rootBundle.loadString(
      'assets/data/milestone_notifications_bn.json',
    );
    final List<dynamic> decoded = jsonDecode(raw);
    setState(() {
      _milestones = decoded;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // চলতি সপ্তাহ বা তার আগের নোটিফিকেশনগুলো উপরে রাখা
    final activeList = _milestones
        .where((m) => (m['week'] as int) <= widget.currentWeek)
        .toList()
        .reversed
        .toList();

    final upcomingList = _milestones
        .where((m) => (m['week'] as int) > widget.currentWeek)
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: _navy,
        foregroundColor: Colors.white,
        title: const Text(
          'গুরুত্বপূর্ণ নোটিফিকেশন',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (activeList.isNotEmpty) ...[
                  const Text(
                    'চলতি ও সাম্প্রতিক বার্তা',
                    style: TextStyle(
                      color: _navy,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...activeList.map((item) {
                    final bool isThisWeek = item['week'] == widget.currentWeek;
                    final DateTime alertDate = widget.lmpDate.add(
                      Duration(days: (item['day'] as int) - 1),
                    );

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isThisWeek
                            ? const Color(0xFFFDF2F8)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isThisWeek ? _pink : const Color(0xFFE2E8F0),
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
                                  color: isThisWeek ? _pink : _navy,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${BanglaHelper.toBanglaNumber(item['week'])}তম সপ্তাহ • ${item['category']}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Text(
                                BanglaHelper.formatBanglaDate(alertDate),
                                style: const TextStyle(
                                  color: Colors.blueGrey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            item['title'] ?? '',
                            style: const TextStyle(
                              color: _navy,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item['body'] ?? '',
                            style: const TextStyle(
                              color: Color(0xFF334155),
                              fontSize: 14,
                              height: 1.45,
                            ),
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
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...upcomingList.map((item) {
                    final DateTime alertDate = widget.lmpDate.add(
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
                          backgroundColor: _navy.withValues(alpha: 0.08),
                          child: const Icon(
                            Icons.notifications_none,
                            color: _navy,
                          ),
                        ),
                        title: Text(
                          item['title'] ?? '',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14.5,
                          ),
                        ),
                        subtitle: Text(
                          '${BanglaHelper.toBanglaNumber(item['week'])}তম সপ্তাহ (${BanglaHelper.formatBanglaDate(alertDate)})',
                          style: const TextStyle(fontSize: 12.5),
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
