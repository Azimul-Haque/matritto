import 'package:flutter/material.dart';

import '../services/storage_service.dart';
import '../utils/bangla_helper.dart';

class HealthLogScreen extends StatefulWidget {
  const HealthLogScreen({super.key});

  @override
  State<HealthLogScreen> createState() => _HealthLogScreenState();
}

class _HealthLogScreenState extends State<HealthLogScreen> {
  List<Map<String, dynamic>> _logs = [];

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  Future<void> _loadLogs() async {
    final data = await StorageService().getHealthLogs();
    setState(() => _logs = data);
  }

  void _showAddDialog() {
    final weightController = TextEditingController();
    final bpController = TextEditingController();
    final noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('নতুন চেকআপ তথ্য যোগ করুন'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: weightController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'বর্তমান ওজন (কেজি)',
                  hintText: 'যেমন: ৫৮',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: bpController,
                decoration: const InputDecoration(
                  labelText: 'রক্তচাপ (Blood Pressure)',
                  hintText: 'যেমন: ১২০/৮০',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: noteController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'চিকিৎসকের পরামর্শ বা নোট',
                  hintText: 'যেমন: আল্ট্রাসনোগ্রাম স্বাভাবিক',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('বাতিল'),
          ),
          FilledButton(
            onPressed: () async {
              if (weightController.text.isEmpty &&
                  noteController.text.isEmpty) {
                return;
              }
              await StorageService.addHealthLog({
                'date': BanglaHelper.formatBanglaDate(DateTime.now()),
                'weight': BanglaHelper.toBanglaNumber(weightController.text),
                'bp': BanglaHelper.toBanglaNumber(bpController.text),
                'note': noteController.text,
              });
              if (context.mounted) Navigator.pop(context);
              _loadLogs();
            },
            child: const Text('সেভ করুন'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ওজন ও চেকআপের হিসাব')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        icon: const Icon(Icons.add),
        label: const Text('তথ্য যোগ করুন'),
      ),
      body: _logs.isEmpty
          ? const Center(child: Text('এখনো কোনো চেকআপের তথ্য যোগ করা হয়নি'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _logs.length,
              itemBuilder: (context, index) {
                final item = _logs[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['date'] ?? '',
                          style: TextStyle(
                            color: Colors.pink.shade700,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Divider(),
                        if ((item['weight'] ?? '').isNotEmpty)
                          Text('ওজন: ${item['weight']} কেজি'),
                        if ((item['bp'] ?? '').isNotEmpty)
                          Text('রক্তচাপ: ${item['bp']}'),
                        if ((item['note'] ?? '').isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text('নোট: ${item['note']}'),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
