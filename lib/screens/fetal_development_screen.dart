import 'package:flutter/material.dart';

import '../services/data_service.dart';
import '../theme/app_theme.dart';
import '../utils/bangla_helper.dart';

class FetalDevelopmentScreen extends StatefulWidget {
  final int initialWeek;
  final int todayPregnancyDay;

  const FetalDevelopmentScreen({
    super.key,
    required this.initialWeek,
    required this.todayPregnancyDay,
  });

  @override
  State<FetalDevelopmentScreen> createState() => _FetalDevelopmentScreenState();
}

class _FetalDevelopmentScreenState extends State<FetalDevelopmentScreen> {
  late int _selectedWeek;

  @override
  void initState() {
    super.initState();
    _selectedWeek = widget.initialWeek.clamp(1, 40);
  }

  @override
  Widget build(BuildContext context) {
    final data = DataService.getWeekData(_selectedWeek);
    final String todayFormatted = BanglaHelper.formatBanglaDate(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.navySubtleGradient,
          ),
        ),
        title: const Text(
          'গর্ভস্থ শিশুর বিকাশ',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            decoration: const BoxDecoration(
              gradient: AppTheme.navySubtleGradient,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.today,
                            color: AppTheme.pink,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'আজ: $todayFormatted',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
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
                          color: AppTheme.pink.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'আজ ${BanglaHelper.toBanglaNumber(widget.todayPregnancyDay)}তম দিন',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton.filled(
                      style: IconButton.styleFrom(
                        backgroundColor: _selectedWeek > 1
                            ? AppTheme.pink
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
                    ),
                    Column(
                      children: [
                        Text(
                          '${BanglaHelper.toBanglaNumber(_selectedWeek)}তম সপ্তাহ',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (_selectedWeek == widget.initialWeek)
                          const Text(
                            'চলতি সপ্তাহ',
                            style: TextStyle(
                              color: Color(0xFFF9A8D4),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                    IconButton.filled(
                      style: IconButton.styleFrom(
                        backgroundColor: _selectedWeek < 40
                            ? AppTheme.pink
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
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.pinkBorder, width: 1.5),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: const BoxDecoration(
                          color: AppTheme.pinkSoft,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.child_friendly_rounded,
                          color: AppTheme.pink,
                          size: 46,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'শিশুর বর্তমান আকার',
                        style: TextStyle(color: Colors.blueGrey, fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        data['size_comparison'] ?? '',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppTheme.navy,
                          fontSize: 22,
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
                          Icon(
                            Icons.auto_awesome,
                            color: AppTheme.navy,
                            size: 22,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'এই সপ্তাহে শিশুর বিকাশ',
                            style: TextStyle(
                              color: AppTheme.navy,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      Text(
                        data['baby_update'] ?? '',
                        style: const TextStyle(fontSize: 16.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppTheme.pinkSoft,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppTheme.pinkBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.favorite_rounded,
                            color: AppTheme.pink,
                            size: 22,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'মায়ের জন্য পরামর্শ',
                            style: TextStyle(
                              color: AppTheme.navy,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 20, color: AppTheme.pinkBorder),
                      Text(
                        data['mom_tip'] ?? '',
                        style: const TextStyle(fontSize: 16.5),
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
        color: AppTheme.bgLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Icon(icon, color: AppTheme.navy, size: 20),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(color: Colors.blueGrey, fontSize: 13),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppTheme.navy,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}
