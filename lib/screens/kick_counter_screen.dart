import 'package:flutter/material.dart';

import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/bangla_helper.dart';

class KickCounterScreen extends StatefulWidget {
  const KickCounterScreen({super.key});

  @override
  State<KickCounterScreen> createState() => _KickCounterScreenState();
}

class _KickCounterScreenState extends State<KickCounterScreen> {
  int _currentKicks = 0;
  DateTime? _startTime;
  var _logs = [];

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    final data = await StorageService.getKickLogs();
    if (mounted) {
      setState(() {
        _logs = data;
      });
    }
  }

  void _recordKick() {
    setState(() {
      _startTime ??= DateTime.now();
      _currentKicks++;
    });
  }

  Future<void> _saveSession() async {
    if (_currentKicks == 0 || _startTime == null) return;
    final durationMinutes = DateTime.now().difference(_startTime!).inMinutes;
    final log = <String, dynamic>{
      'date': BanglaHelper.formatBanglaDate(DateTime.now()),
      'kicks': _currentKicks,
      'minutes': durationMinutes < 1 ? 1 : durationMinutes,
    };
    await StorageService.addKickLog(log);
    setState(() {
      _currentKicks = 0;
      _startTime = null;
    });
    await _loadLogs();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('নড়াচড়ার হিসাব সংরক্ষণ করা হয়েছে')),
      );
    }
  }

  Future<void> _confirmDeleteKick(int index) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('রেকর্ড মুছে ফেলুন'),
        content: const Text(
          'আপনি কি নিশ্চিতভাবে এই নড়াচড়ার রেকর্ডটি মুছে ফেলতে চান?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('বাতিল'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('মুছে ফেলুন'),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      await StorageService.deleteKickLog(index);
      await _loadLogs();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('রেকর্ডটি মুছে ফেলা হয়েছে')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.navySubtleGradient,
          ),
        ),
        title: const Text(
          'শিশুর নড়াচড়া গণনা',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.pinkBorder),
              ),
              child: Column(
                children: [
                  const Text(
                    'শিশু নড়ে উঠলেই নিচের বাটনে চাপ দিন',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 18),
                  GestureDetector(
                    onTap: _recordKick,
                    child: Container(
                      width: 136,
                      height: 136,
                      decoration: BoxDecoration(
                        color: AppTheme.pink,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.pink.withValues(alpha: 0.28),
                            blurRadius: 14,
                            spreadRadius: 3,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.child_care,
                            color: Colors.white,
                            size: 38,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${BanglaHelper.toBanglaNumber(_currentKicks)} বার',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton(
                        onPressed: () => setState(() {
                          _currentKicks = 0;
                          _startTime = null;
                        }),
                        child: const Text('রিসেট'),
                      ),
                      const SizedBox(width: 12),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppTheme.navy,
                        ),
                        onPressed: _saveSession,
                        child: const Text('হিসাব সেভ করুন'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'পূর্ববর্তী রেকর্ডসমূহ',
                style: TextStyle(
                  color: AppTheme.navy,
                  fontSize: 17.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _logs.isEmpty
                  ? const Center(child: Text('এখনো কোনো রেকর্ড সংরক্ষিত নেই'))
                  : ListView.builder(
                      itemCount: _logs.length,
                      itemBuilder: (context, index) {
                        final item = _logs[index];
                        return Card(
                          elevation: 0,
                          color: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                            side: const BorderSide(color: Color(0xFFE2E8F0)),
                          ),
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: const CircleAvatar(
                              backgroundColor: AppTheme.pinkSoft,
                              child: Icon(
                                Icons.favorite,
                                color: AppTheme.pink,
                                size: 20,
                              ),
                            ),
                            title: Text(
                              '${BanglaHelper.toBanglaNumber(item['kicks'])} বার নড়াচড়া (${BanglaHelper.toBanglaNumber(item['minutes'])} মিনিটে)',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(item['date'] ?? ''),
                            trailing: IconButton(
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: Colors.redAccent,
                              ),
                              tooltip: 'মুছে ফেলুন',
                              onPressed: () => _confirmDeleteKick(index),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
