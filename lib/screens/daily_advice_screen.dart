import 'package:flutter/material.dart';

import '../utils/bangla_helper.dart';

class DailyAdviceScreen extends StatefulWidget {
  final List<dynamic> dailyAdviceList;
  final int todayDayNumber;

  const DailyAdviceScreen({
    super.key,
    required this.dailyAdviceList,
    required this.todayDayNumber,
  });

  @override
  State<DailyAdviceScreen> createState() => _DailyAdviceScreenState();
}

class _DailyAdviceScreenState extends State<DailyAdviceScreen> {
  late int _selectedDay;

  static const Color _navy = Color(0xFF0F172A);
  static const Color _pink = Color(0xFFEC4899);

  @override
  void initState() {
    super.initState();
    _selectedDay = widget.todayDayNumber.clamp(1, 280);
  }

  Map<String, dynamic> _getAdviceForDay(int day) {
    if (widget.dailyAdviceList.isEmpty) {
      return {
        'day': day,
        'caption': 'সুস্থ ও পুষ্টিকর দিন কাটান',
        'description':
            'পর্যাপ্ত পানি পান করুন, সুষম খাবার খান এবং নিয়মিত বিশ্রাম নিন।',
      };
    }
    return widget.dailyAdviceList.firstWhere(
      (item) => item['day'] == day,
      orElse: () => widget.dailyAdviceList.first,
    );
  }

  @override
  Widget build(BuildContext context) {
    final advice = _getAdviceForDay(_selectedDay);
    final int weekOfDay = ((_selectedDay - 1) ~/ 7) + 1;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: _navy,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'আজকের পরামর্শ',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (_selectedDay != widget.todayDayNumber)
            TextButton.icon(
              onPressed: () =>
                  setState(() => _selectedDay = widget.todayDayNumber),
              icon: const Icon(Icons.today, color: Color(0xFFF472B6), size: 18),
              label: const Text(
                'আজকে ফিরুন',
                style: TextStyle(
                  color: Color(0xFFF472B6),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // দিন পরিবর্তনের হেডার বার
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 22),
            decoration: const BoxDecoration(
              color: _navy,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: _selectedDay > 1 ? _pink : Colors.white12,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _selectedDay > 1
                      ? () => setState(() => _selectedDay--)
                      : null,
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                  tooltip: 'পূর্ববর্তী দিন',
                ),
                Column(
                  children: [
                    Text(
                      '${BanglaHelper.toBanglaNumber(_selectedDay)}তম দিন (মোট ২৮০ দিন)',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${BanglaHelper.toBanglaNumber(weekOfDay)}তম সপ্তাহের পরামর্শ',
                      style: const TextStyle(
                        color: Color(0xFFF472B6),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: _selectedDay < 280
                        ? _pink
                        : Colors.white12,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _selectedDay < 280
                      ? () => setState(() => _selectedDay++)
                      : null,
                  icon: const Icon(Icons.arrow_forward_ios_rounded, size: 20),
                  tooltip: 'পরবর্তী দিন',
                ),
              ],
            ),
          ),

          // পরামর্শের মূল কার্ড
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: const Color(0xFFFCE7F3),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _navy.withValues(alpha: 0.06),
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
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFDF2F8),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.lightbulb_rounded,
                            color: _pink,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _navy,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _selectedDay == widget.todayDayNumber
                                ? 'আজকের বিশেষ টিপস'
                                : 'দিন ${BanglaHelper.toBanglaNumber(_selectedDay)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      advice['caption'] ?? '',
                      style: const TextStyle(
                        color: _navy,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        height: 1.35,
                      ),
                    ),
                    const Divider(height: 28, color: Color(0xFFF1F5F9)),
                    Text(
                      advice['description'] ?? '',
                      style: const TextStyle(
                        color: Color(0xFF1E293B),
                        fontSize: 16.5,
                        height: 1.65,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
