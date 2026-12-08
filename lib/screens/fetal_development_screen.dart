import 'package:flutter/material.dart';

import '../utils/bangla_helper.dart';

class FetalDevelopmentScreen extends StatefulWidget {
  final List<dynamic> weeksData;
  final int initialWeek;
  final int todayPregnancyDay;

  const FetalDevelopmentScreen({
    super.key,
    required this.weeksData,
    required this.initialWeek,
    required this.todayPregnancyDay,
  });

  @override
  State<FetalDevelopmentScreen> createState() => _FetalDevelopmentScreenState();
}

class _FetalDevelopmentScreenState extends State<FetalDevelopmentScreen> {
  late int _selectedWeek;

  static const Color _navy = Color(0xFF0F172A);
  static const Color _navyCard = Color(0xFF1E293B);
  static const Color _pink = Color(0xFFEC4899);

  @override
  void initState() {
    super.initState();
    _selectedWeek = widget.initialWeek.clamp(1, 40);
  }

  Map<String, dynamic> _getSelectedWeekData() {
    if (widget.weeksData.isEmpty) {
      return {
        'week': _selectedWeek,
        'size_comparison': 'সুস্থভাবে বেড়ে উঠছে',
        'length': 'তথ্য নেই',
        'weight': 'তথ্য নেই',
        'baby_update': 'শিশুর স্বাভাবিক বিকাশ ঘটছে।',
        'mom_tip': 'পুষ্টিকর খাবার খান ও পর্যাপ্ত বিশ্রাম নিন।',
      };
    }
    return widget.weeksData.firstWhere(
      (item) => item['week'] == _selectedWeek,
      orElse: () => widget.weeksData.first,
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = _getSelectedWeekData();
    final String todayFormatted = BanglaHelper.formatBanglaDate(DateTime.now());

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: _navy,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'গর্ভস্থ শিশুর বিকাশ',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          // উপরের নেভি ব্লু স্ট্যাটাস ও সপ্তাহ পরিবর্তনের অ্যারো বার
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            decoration: const BoxDecoration(
              color: _navy,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
            child: Column(
              children: [
                // আজকের তারিখ ও আজকের দিনের সংখ্যা
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: _navyCard,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.today, color: _pink, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            'আজ: $todayFormatted',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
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
                          color: _pink.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'আজ ${BanglaHelper.toBanglaNumber(widget.todayPregnancyDay)}তম দিন',
                          style: const TextStyle(
                            color: Color(0xFFF472B6),
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // পূর্ববর্তী ও পরবর্তী সপ্তাহের অ্যারো নেভিগেটর
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton.filled(
                      style: IconButton.styleFrom(
                        backgroundColor: _selectedWeek > 1
                            ? _pink
                            : Colors.white12,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _selectedWeek > 1
                          ? () => setState(() => _selectedWeek--)
                          : null,
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 20,
                      ),
                      tooltip: 'পূর্ববর্তী সপ্তাহ',
                    ),
                    Column(
                      children: [
                        Text(
                          '${BanglaHelper.toBanglaNumber(_selectedWeek)}তম সপ্তাহ',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (_selectedWeek == widget.initialWeek)
                          const Text(
                            'চলতি সপ্তাহ',
                            style: TextStyle(
                              color: Color(0xFFF472B6),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                    IconButton.filled(
                      style: IconButton.styleFrom(
                        backgroundColor: _selectedWeek < 40
                            ? _pink
                            : Colors.white12,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _selectedWeek < 40
                          ? () => setState(() => _selectedWeek++)
                          : null,
                      icon: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 20,
                      ),
                      tooltip: 'পরবর্তী সপ্তাহ',
                    ),
                  ],
                ),
              ],
            ),
          ),

          // মূল বিস্তারিত অংশ
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // ১. শিশুর বর্তমান আকারের হিরো কার্ড
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFFCE7F3),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _navy.withValues(alpha: 0.05),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFDF2F8), Color(0xFFFCE7F3)],
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.child_friendly_rounded,
                          color: _pink,
                          size: 48,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'শিশুর বর্তমান আকার',
                        style: TextStyle(color: Colors.blueGrey, fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        data['size_comparison'] ?? '',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: _navy,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _MetricBox(
                              icon: Icons.straighten_rounded,
                              label: 'গড় দৈর্ঘ্য',
                              value: data['length'] ?? '-',
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _MetricBox(
                              icon: Icons.scale_rounded,
                              label: 'গড় ওজন',
                              value: data['weight'] ?? '-',
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ২. শিশুর বিকাশ কার্ড
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.auto_awesome, color: _navy, size: 22),
                          SizedBox(width: 8),
                          Text(
                            'এই সপ্তাহে শিশুর বিকাশ',
                            style: TextStyle(
                              color: _navy,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      Text(
                        data['baby_update'] ?? '',
                        style: const TextStyle(
                          color: Color(0xFF1E293B),
                          fontSize: 15.5,
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ৩. মায়ের জন্য পরামর্শ কার্ড
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDF2F8),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFFBCFE8)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.favorite_rounded, color: _pink, size: 22),
                          SizedBox(width: 8),
                          Text(
                            'মায়ের জন্য পরামর্শ',
                            style: TextStyle(
                              color: _navy,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 20, color: Color(0xFFFBCFE8)),
                      Text(
                        data['mom_tip'] ?? '',
                        style: const TextStyle(
                          color: Color(0xFF1E293B),
                          fontSize: 15.5,
                          height: 1.55,
                        ),
                      ),
                    ],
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

class _MetricBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MetricBox({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF0F172A), size: 20),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(color: Colors.blueGrey, fontSize: 12),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF0F172A),
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
