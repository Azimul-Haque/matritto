import 'package:flutter/material.dart';

import '../services/data_service.dart';
import '../theme/app_theme.dart';
import '../utils/bangla_helper.dart';

class DailyAdviceScreen extends StatefulWidget {
  final int todayDayNumber;

  const DailyAdviceScreen({super.key, required this.todayDayNumber});

  @override
  State<DailyAdviceScreen> createState() => _DailyAdviceScreenState();
}

class _DailyAdviceScreenState extends State<DailyAdviceScreen> {
  late int _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = widget.todayDayNumber.clamp(1, 280);
  }

  @override
  Widget build(BuildContext context) {
    final advice = DataService.getAdviceForDay(_selectedDay);
    final int weekOfDay = ((_selectedDay - 1) ~/ 7) + 1;

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.navySubtleGradient,
          ),
        ),
        title: const Text(
          'আজকের পরামর্শ',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          if (_selectedDay != widget.todayDayNumber)
            TextButton.icon(
              onPressed: () =>
                  setState(() => _selectedDay = widget.todayDayNumber),
              icon: const Icon(Icons.today, color: Color(0xFFF9A8D4), size: 18),
              label: const Text(
                'আজকে ফিরুন',
                style: TextStyle(
                  color: Color(0xFFF9A8D4),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 22),
            decoration: const BoxDecoration(
              gradient: AppTheme.navySubtleGradient,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: _selectedDay > 1
                        ? AppTheme.pink
                        : Colors.white12,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _selectedDay > 1
                      ? () => setState(() => _selectedDay--)
                      : null,
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                ),
                Column(
                  children: [
                    Text(
                      '${BanglaHelper.toBanglaNumber(_selectedDay)}তম দিন (মোট ২৮০ দিন)',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${BanglaHelper.toBanglaNumber(weekOfDay)}তম সপ্তাহের পরামর্শ',
                      style: const TextStyle(
                        color: Color(0xFFF9A8D4),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                IconButton.filled(
                  style: IconButton.styleFrom(
                    backgroundColor: _selectedDay < 280
                        ? AppTheme.pink
                        : Colors.white12,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _selectedDay < 280
                      ? () => setState(() => _selectedDay++)
                      : null,
                  icon: const Icon(Icons.arrow_forward_ios_rounded, size: 20),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppTheme.pinkBorder, width: 1.5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.pinkSoft,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.lightbulb_rounded,
                            color: AppTheme.pink,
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
                            color: AppTheme.navy,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _selectedDay == widget.todayDayNumber
                                ? 'আজকের বিশেষ টিপস'
                                : 'দিন ${BanglaHelper.toBanglaNumber(_selectedDay)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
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
                        color: AppTheme.navy,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(height: 28),
                    Text(
                      advice['description'] ?? '',
                      style: const TextStyle(fontSize: 17.5, height: 1.6),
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
