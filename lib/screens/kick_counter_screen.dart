import 'package:flutter/material.dart';

import '../services/storage_service.dart';
import '../utils/bangla_helper.dart';

class KickCounterScreen extends StatefulWidget {
  const KickCounterScreen({super.key});

  @override
  State<KickCounterScreen> createState() => _KickCounterScreenState();
}

class _KickCounterScreenState extends State<KickCounterScreen> {
  int _currentKicks = 0;
  DateTime? _startTime;
  List<Map<String, dynamic>> _logs = [];

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    final data = await StorageService().getKickLogs(); // এখানে () থাকবে না
    setState(() => _logs = data);
  }

  void _recordKick() {
    setState(() {
      _startTime ??= DateTime.now();
      _currentKicks++;
    });
  }

  Future<void> _saveSession() async {
    if (_currentKicks == 0) return;
    final durationMinutes = DateTime.now().difference(_startTime!).inMinutes;
    final log = {
      'date': BanglaHelper.formatBanglaDate(DateTime.now()),
      'kicks': _currentKicks,
      'minutes': durationMinutes < 1 ? 1 : durationMinutes,
    };
    await StorageService.addKickLog(log);
    setState(() {
      _currentKicks = 0;
      _startTime = null;
    });
    _loadLogs();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('নড়াচড়ার হিসাব সংরক্ষণ করা হয়েছে')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('শিশুর নড়াচড়া গণনা')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text(
                      'শিশু নড়ে উঠলেই নিচের বাটনে চাপ দিন',
                      style: TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 20),
                    GestureDetector(
                      onTap: _recordKick,
                      child: Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          color: Colors.pink.shade400,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.pink.withOpacity(0.3),
                              blurRadius: 12,
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.child_care,
                              color: Colors.white,
                              size: 40,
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
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        OutlinedButton(
                          onPressed: () => setState(() {
                            _currentKicks = 0;
                            _startTime = null;
                          }),
                          child: const Text('মুছে ফেলুন'),
                        ),
                        const SizedBox(width: 12),
                        FilledButton(
                          onPressed: _saveSession,
                          child: const Text('হিসাব সেভ করুন'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'পূর্ববর্তী রেকর্ডসমূহ',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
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
                          child: ListTile(
                            leading: const Icon(
                              Icons.favorite,
                              color: Colors.pink,
                            ),
                            title: Text(
                              '${BanglaHelper.toBanglaNumber(item['kicks'])} বার নড়াচড়া (${BanglaHelper.toBanglaNumber(item['minutes'])} মিনিটে)',
                            ),
                            subtitle: Text(item['date']),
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
