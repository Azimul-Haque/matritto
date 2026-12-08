import 'package:flutter/material.dart';

import '../services/storage_service.dart';
import '../theme/app_theme.dart';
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
    final data = await StorageService.getHealthLogs();
    if (mounted) {
      setState(() => _logs = data);
    }
  }

  // নতুন যোগ বা এডিট করার ডায়ালগ
  void _showLogDialog({int? editIndex, Map<String, dynamic>? existingItem}) {
    final weightController = TextEditingController(
      text: existingItem?['weight'] ?? '',
    );
    final bpController = TextEditingController(text: existingItem?['bp'] ?? '');
    final noteController = TextEditingController(
      text: existingItem?['note'] ?? '',
    );

    final bool isEditing = editIndex != null;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          isEditing ? 'চেকআপ তথ্য সংশোধন করুন' : 'নতুন চেকআপ তথ্য যোগ করুন',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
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
            style: FilledButton.styleFrom(backgroundColor: AppTheme.navy),
            onPressed: () async {
              if (weightController.text.isEmpty &&
                  bpController.text.isEmpty &&
                  noteController.text.isEmpty) {
                return;
              }

              final entry = {
                'date': isEditing
                    ? (existingItem?['date'] ??
                          BanglaHelper.formatBanglaDate(DateTime.now()))
                    : BanglaHelper.formatBanglaDate(DateTime.now()),
                'weight': BanglaHelper.toBanglaNumber(weightController.text),
                'bp': BanglaHelper.toBanglaNumber(bpController.text),
                'note': noteController.text,
              };

              if (isEditing) {
                await StorageService.updateHealthLog(editIndex, entry);
              } else {
                await StorageService.addHealthLog(entry);
              }

              if (context.mounted) Navigator.pop(context);
              _loadLogs();
            },
            child: Text(isEditing ? 'আপডেট করুন' : 'সেভ করুন'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteLog(int index) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('তথ্য মুছে ফেলুন'),
        content: const Text(
          'আপনি কি নিশ্চিতভাবে এই চেকআপের তথ্যটি মুছে ফেলতে চান?',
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
      await StorageService.deleteHealthLog(index);
      _loadLogs();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('চেকআপের তথ্য মুছে ফেলা হয়েছে')),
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
          'ওজন ও চেকআপের হিসাব',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.pink,
        foregroundColor: Colors.white,
        onPressed: () => _showLogDialog(),
        icon: const Icon(Icons.add),
        label: const Text(
          'তথ্য যোগ করুন',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: _logs.isEmpty
          ? const Center(child: Text('এখনো কোনো চেকআপের তথ্য যোগ করা হয়নি'))
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
              itemCount: _logs.length,
              itemBuilder: (context, index) {
                final item = _logs[index];
                return Card(
                  elevation: 0,
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              item['date'] ?? '',
                              style: const TextStyle(
                                color: AppTheme.pink,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    color: AppTheme.navy,
                                    size: 20,
                                  ),
                                  tooltip: 'সংশোধন করুন',
                                  onPressed: () => _showLogDialog(
                                    editIndex: index,
                                    existingItem: item,
                                  ),
                                ),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: Colors.redAccent,
                                    size: 20,
                                  ),
                                  tooltip: 'মুছে ফেলুন',
                                  onPressed: () => _confirmDeleteLog(index),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const Divider(height: 12),
                        if ((item['weight'] ?? '').isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text('ওজন: ${item['weight']} কেজি'),
                          ),
                        if ((item['bp'] ?? '').isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text('রক্তচাপ: ${item['bp']}'),
                          ),
                        if ((item['note'] ?? '').isNotEmpty)
                          Text('নোট: ${item['note']}'),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
