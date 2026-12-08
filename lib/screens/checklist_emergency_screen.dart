import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/notification_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/bangla_helper.dart';

class ChecklistEmergencyScreen extends StatefulWidget {
  const ChecklistEmergencyScreen({super.key});

  @override
  State<ChecklistEmergencyScreen> createState() =>
      _ChecklistEmergencyScreenState();
}

class _ChecklistEmergencyScreenState extends State<ChecklistEmergencyScreen> {
  List<Map<String, dynamic>> _bagItems = <Map<String, dynamic>>[];
  Map<String, String> _contacts = <String, String>{};
  Map<String, bool> _notifPrefs = <String, bool>{
    'milestoneAlerts': true,
    'dailyAdviceReminder': true,
  };
  String _selectedCategory = 'সব';

  static const List<String> _categories = <String>[
    'সব',
    'মায়ের জন্য',
    'নবজাতকের জন্য',
    'কাগজপত্র',
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final List<Map<String, dynamic>> bag =
        await StorageService.getSmartHospitalBag();
    final Map<String, String> contacts =
        await StorageService.getEmergencyContacts();
    final Map<String, bool> notif = await StorageService.getNotificationPrefs();
    if (mounted) {
      setState(() {
        _bagItems = bag;
        _contacts = contacts;
        _notifPrefs = notif;
      });
    }
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  void _editContactsDialog() {
    final TextEditingController docName = TextEditingController(
      text: _contacts['doctorName'],
    );
    final TextEditingController docPhone = TextEditingController(
      text: _contacts['doctorPhone'],
    );
    final TextEditingController hospName = TextEditingController(
      text: _contacts['hospitalName'],
    );
    final TextEditingController hospPhone = TextEditingController(
      text: _contacts['hospitalPhone'],
    );

    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text(
          'জরুরি নম্বর পরিবর্তন করুন',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: docName,
                decoration: const InputDecoration(labelText: 'চিকিৎসকের নাম'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: docPhone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'চিকিৎসকের মোবাইল নম্বর',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: hospName,
                decoration: const InputDecoration(labelText: 'হাসপাতালের নাম'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: hospPhone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'হাসপাতালের নম্বর',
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
              final Map<String, String> updated = <String, String>{
                'doctorName': docName.text,
                'doctorPhone': docPhone.text,
                'hospitalName': hospName.text,
                'hospitalPhone': hospPhone.text,
              };
              await StorageService.saveEmergencyContacts(updated);
              if (context.mounted) Navigator.pop(context);
              _loadData();
            },
            child: const Text('সেভ করুন'),
          ),
        ],
      ),
    );
  }

  void _showAddBagItemDialog() {
    final TextEditingController titleController = TextEditingController();
    String pickedCategory = 'মায়ের জন্য';

    showDialog(
      context: context,
      builder: (BuildContext context) => StatefulBuilder(
        builder: (BuildContext context, StateSetter setDialogState) =>
            AlertDialog(
              title: const Text(
                'নতুন প্রয়োজনীয় জিনিস যোগ করুন',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: titleController,
                    autofocus: true,
                    decoration: const InputDecoration(
                      labelText: 'আইটেমের নাম',
                      hintText: 'যেমন: গরম পানির ফ্লাস্ক',
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'ক্যাটাগরি নির্বাচন করুন:',
                    style: TextStyle(fontSize: 13.5, color: Colors.blueGrey),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children:
                        <String>['মায়ের জন্য', 'নবজাতকের জন্য', 'কাগজপত্র'].map(
                          (String cat) {
                            final bool selected = pickedCategory == cat;
                            return ChoiceChip(
                              label: Text(cat),
                              selected: selected,
                              selectedColor: AppTheme.pinkSoft,
                              labelStyle: TextStyle(
                                color: selected ? AppTheme.pink : AppTheme.navy,
                                fontWeight: selected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                              onSelected: (_) =>
                                  setDialogState(() => pickedCategory = cat),
                            );
                          },
                        ).toList(),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('বাতিল'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: AppTheme.navy),
                  onPressed: () async {
                    final String text = titleController.text.trim();
                    if (text.isEmpty) return;

                    final List<Map<String, dynamic>> updated =
                        List<Map<String, dynamic>>.from(_bagItems);
                    updated.add(<String, dynamic>{
                      'id': DateTime.now().millisecondsSinceEpoch.toString(),
                      'title': text,
                      'category': pickedCategory,
                      'checked': false,
                      'isCustom': true,
                    });
                    await StorageService.saveSmartHospitalBag(updated);
                    if (context.mounted) Navigator.pop(context);
                    _loadData();
                  },
                  child: const Text('যোগ করুন'),
                ),
              ],
            ),
      ),
    );
  }

  Future<void> _toggleNotificationSetting(String key, bool value) async {
    setState(() {
      _notifPrefs[key] = value;
    });
    await StorageService.saveNotificationPrefs(_notifPrefs);

    if (value) {
      final DateTime? lmp = await StorageService.getLmpDate();
      if (lmp != null) {
        await NotificationService.schedulePregnancyNotifications(lmp);
      }
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text(
            value
                ? 'নোটিফিকেশন রিমাইন্ডার চালু করা হয়েছে'
                : 'নোটিফিকেশন রিমাইন্ডার বন্ধ করা হয়েছে',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final int totalCount = _bagItems.length;
    final int checkedCount = _bagItems
        .where((Map<String, dynamic> e) => e['checked'] == true)
        .length;
    final double progressRatio = totalCount == 0
        ? 0.0
        : checkedCount / totalCount;
    final int percent = (progressRatio * 100).round();

    final List<Map<String, dynamic>> filteredItems = _selectedCategory == 'সব'
        ? _bagItems
        : _bagItems
              .where(
                (Map<String, dynamic> e) => e['category'] == _selectedCategory,
              )
              .toList();

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.heroHeaderGradient,
          ),
        ),
        title: const Text(
          'সহায়তা ও আরও',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ১. জরুরি যোগাযোগ সেকশন
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.emergency_rounded, color: AppTheme.pink, size: 22),
                  SizedBox(width: 6),
                  Text(
                    'জরুরি যোগাযোগ',
                    style: TextStyle(
                      color: AppTheme.navy,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              TextButton.icon(
                onPressed: _editContactsDialog,
                icon: const Icon(Icons.edit_outlined, size: 17),
                label: const Text('নম্বর পরিবর্তন'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Card(
            elevation: 0,
            color: AppTheme.pinkSoft,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppTheme.pinkBorder),
            ),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppTheme.pink,
                child: Icon(Icons.medical_services, color: Colors.white),
              ),
              title: Text(
                _contacts['doctorName'] ?? '',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(_contacts['doctorPhone'] ?? ''),
              trailing: IconButton.filled(
                style: IconButton.styleFrom(backgroundColor: Colors.green),
                icon: const Icon(
                  Icons.call_rounded,
                  color: Colors.white,
                  size: 22,
                ),
                onPressed: () => _makePhoneCall(_contacts['doctorPhone'] ?? ''),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            elevation: 0,
            color: AppTheme.navySoftWhite,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Color(0xFFC7D2FE)),
            ),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppTheme.navy,
                child: Icon(Icons.local_hospital, color: Colors.white),
              ),
              title: Text(
                _contacts['hospitalName'] ?? '',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(_contacts['hospitalPhone'] ?? ''),
              trailing: IconButton.filled(
                style: IconButton.styleFrom(backgroundColor: Colors.green),
                icon: const Icon(
                  Icons.call_rounded,
                  color: Colors.white,
                  size: 22,
                ),
                onPressed: () =>
                    _makePhoneCall(_contacts['hospitalPhone'] ?? ''),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // ২. স্মার্ট ব্যাগ চেকলিস্ট সেকশন
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.backpack_rounded, color: AppTheme.navy, size: 22),
                  SizedBox(width: 6),
                  Text(
                    'স্মার্ট ব্যাগ চেকলিস্ট',
                    style: TextStyle(
                      color: AppTheme.navy,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              FilledButton.tonalIcon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.pinkSoft,
                  foregroundColor: AppTheme.pink,
                ),
                onPressed: _showAddBagItemDialog,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text(
                  'আইটেম যোগ',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // স্মার্ট প্রোগ্রেস সামারি কার্ড
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'প্রস্তুতি সম্পন্ন: ${BanglaHelper.toBanglaNumber(checkedCount)} / ${BanglaHelper.toBanglaNumber(totalCount)} টি',
                      style: const TextStyle(
                        color: AppTheme.navy,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: percent == 100
                            ? Colors.green.shade50
                            : AppTheme.pinkSoft,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${BanglaHelper.toBanglaNumber(percent)}%',
                        style: TextStyle(
                          color: percent == 100 ? Colors.green : AppTheme.pink,
                          fontWeight: FontWeight.bold,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progressRatio,
                    minHeight: 7,
                    backgroundColor: const Color(0xFFE2E8F0),
                    color: percent == 100 ? Colors.green : AppTheme.pink,
                  ),
                ),
                const SizedBox(height: 14),
                // ক্যাটাগরি ফিল্টার চিপস
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _categories.map((String cat) {
                      final bool isSelected = _selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(cat),
                          selected: isSelected,
                          selectedColor: AppTheme.navy,
                          backgroundColor: AppTheme.bgLight,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : AppTheme.navy,
                            fontWeight: FontWeight.bold,
                            fontSize: 13.5,
                          ),
                          onSelected: (_) =>
                              setState(() => _selectedCategory = cat),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const Divider(height: 20),
                // চেকলিস্ট আইটেমসমূহ
                ...filteredItems.map((Map<String, dynamic> item) {
                  final bool isChecked = item['checked'] == true;
                  final bool isCustom = item['isCustom'] == true;
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () async {
                      final int idx = _bagItems.indexWhere(
                        (Map<String, dynamic> e) => e['id'] == item['id'],
                      );
                      if (idx != -1) {
                        setState(() {
                          _bagItems[idx]['checked'] = !isChecked;
                        });
                        await StorageService.saveSmartHospitalBag(_bagItems);
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Icon(
                            isChecked
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            color: isChecked ? Colors.green : AppTheme.navy,
                            size: 24,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['title'] ?? '',
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    decoration: isChecked
                                        ? TextDecoration.lineThrough
                                        : null,
                                    color: isChecked
                                        ? Colors.blueGrey
                                        : AppTheme.textDark,
                                  ),
                                ),
                                Text(
                                  item['category'] ?? '',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.pink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (isCustom)
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: Colors.redAccent,
                              ),
                              onPressed: () async {
                                setState(() {
                                  _bagItems.removeWhere(
                                    (Map<String, dynamic> e) =>
                                        e['id'] == item['id'],
                                  );
                                });
                                await StorageService.saveSmartHospitalBag(
                                  _bagItems,
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ৩. নোটিফিকেশন সেটিংস সেকশন
          const Row(
            children: [
              Icon(
                Icons.notifications_active_outlined,
                color: AppTheme.navy,
                size: 22,
              ),
              SizedBox(width: 6),
              Text(
                'নোটিফিকেশন সেটিংস',
                style: TextStyle(
                  color: AppTheme.navy,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                SwitchListTile(
                  activeThumbColor: AppTheme.pink,
                  title: const Text(
                    'সাপ্তাহিক মাইলস্টোন ও চেকআপ অ্যালার্ট',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    'গুরুত্বপূর্ণ সপ্তাহ ও পরীক্ষার সময় রিমাইন্ডার পাঠাবে',
                  ),
                  value: _notifPrefs['milestoneAlerts'] ?? true,
                  onChanged: (bool val) =>
                      _toggleNotificationSetting('milestoneAlerts', val),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  activeThumbColor: AppTheme.pink,
                  title: const Text(
                    'দৈনিক স্বাস্থ্য পরামর্শ রিমাইন্ডার',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text('প্রতিদিনের বিশেষ যত্ন ও পুষ্টি বার্তা'),
                  value: _notifPrefs['dailyAdviceReminder'] ?? true,
                  onChanged: (bool val) =>
                      _toggleNotificationSetting('dailyAdviceReminder', val),
                ),
                // for testing purposes: cancel all notifications
                // for testing purposes: cancel all notifications
                // for testing purposes: cancel all notifications
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.notifications_paused_outlined,
                    color: AppTheme.navy,
                  ),
                  title: const Text(
                    'নোটিফিকেশন পরীক্ষা করুন',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    'বাটনে চেপে অ্যাপটি মিনিমাইজ করুন—১০ সেকেন্ড পর নোটিফিকেশন আসবে',
                  ),
                  trailing: FilledButton.tonal(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.pinkSoft,
                      foregroundColor: AppTheme.pink,
                    ),
                    onPressed: () async {
                      await NotificationService.showInstantTestNotification();
                      await NotificationService.schedule10SecondTestNotification();
                      final int count =
                          await NotificationService.getPendingNotificationCount();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'টেস্ট পাঠানো হয়েছে (মোট শিডিউলড: ${BanglaHelper.toBanglaNumber(count)}টি)',
                            ),
                          ),
                        );
                      }
                    },
                    child: const Text(
                      'টেস্ট',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                // for testing purposes: cancel all notifications
                // for testing purposes: cancel all notifications
                // for testing purposes: cancel all notifications
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ৪. আধুনিক ও পরিচ্ছন্ন ডেভেলপার ক্রেডিট কার্ড
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[Colors.white, AppTheme.navySoftWhite],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFC7D2FE)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: AppTheme.heroHeaderGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.favorite_rounded,
                    color: Color(0xFFF9A8D4),
                    size: 28,
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'মাতৃত্ব (Matritto) • সংস্করণ ১.০.০',
                        style: TextStyle(
                          color: AppTheme.pink,
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'পরিকল্পনা ও উন্নয়নে',
                        style: TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'এ. এইচ. এম. আজিমুল হক',
                        style: TextStyle(
                          color: AppTheme.navy,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 3),
                      Row(
                        children: [
                          Icon(
                            Icons.mail_outline_rounded,
                            size: 14,
                            color: Color(0xFF475569),
                          ),
                          SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              'bsse0519@iit.du.ac.bd',
                              style: TextStyle(
                                color: Color(0xFF475569),
                                fontSize: 13.5,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
