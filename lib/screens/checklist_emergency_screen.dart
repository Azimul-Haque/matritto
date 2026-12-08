import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/storage_service.dart';

class ChecklistEmergencyScreen extends StatefulWidget {
  const ChecklistEmergencyScreen({super.key});

  @override
  State<ChecklistEmergencyScreen> createState() =>
      _ChecklistEmergencyScreenState();
}

class _ChecklistEmergencyScreenState extends State<ChecklistEmergencyScreen> {
  Map<String, bool> _bagItems = {};
  Map<String, String> _contacts = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final bag = await StorageService().getHospitalBag();
    final contacts = await StorageService().getEmergencyContacts();
    setState(() {
      _bagItems = bag;
      _contacts = contacts;
    });
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  void _editContactsDialog() {
    final docName = TextEditingController(text: _contacts['doctorName']);
    final docPhone = TextEditingController(text: _contacts['doctorPhone']);
    final hospName = TextEditingController(text: _contacts['hospitalName']);
    final hospPhone = TextEditingController(text: _contacts['hospitalPhone']);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('জরুরি নম্বর পরিবর্তন করুন'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: docName,
                decoration: const InputDecoration(labelText: 'চিকিৎসকের নাম'),
              ),
              TextField(
                controller: docPhone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'চিকিৎসকের মোবাইল নম্বর',
                ),
              ),
              TextField(
                controller: hospName,
                decoration: const InputDecoration(labelText: 'হাসপাতালের নাম'),
              ),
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
            onPressed: () async {
              final updated = {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('জরুরি নম্বর ও ব্যাগ প্রস্তুতি'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'নম্বর এডিট করুন',
            onPressed: _editContactsDialog,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'জরুরি যোগাযোগ (এক ক্লিকে কল)',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Card(
            color: Colors.red.shade50,
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Colors.red,
                child: Icon(Icons.medical_services, color: Colors.white),
              ),
              title: Text(_contacts['doctorName'] ?? ''),
              subtitle: Text(_contacts['doctorPhone'] ?? ''),
              trailing: IconButton(
                icon: const Icon(Icons.call, color: Colors.green, size: 30),
                onPressed: () => _makePhoneCall(_contacts['doctorPhone'] ?? ''),
              ),
            ),
          ),
          Card(
            color: Colors.red.shade50,
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Colors.red,
                child: Icon(Icons.local_hospital, color: Colors.white),
              ),
              title: Text(_contacts['hospitalName'] ?? ''),
              subtitle: Text(_contacts['hospitalPhone'] ?? ''),
              trailing: IconButton(
                icon: const Icon(Icons.call, color: Colors.green, size: 30),
                onPressed: () =>
                    _makePhoneCall(_contacts['hospitalPhone'] ?? ''),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'হাসপাতালের ব্যাগ চেকলিস্ট',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ..._bagItems.keys.map((item) {
            return CheckboxListTile(
              title: Text(item),
              value: _bagItems[item],
              activeColor: Colors.pink,
              onChanged: (val) async {
                setState(() => _bagItems[item] = val ?? false);
                await StorageService.saveHospitalBag(_bagItems);
              },
            );
          }),
        ],
      ),
    );
  }
}
