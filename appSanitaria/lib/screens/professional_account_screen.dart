import 'package:flutter/material.dart';
import '../services/settings_service.dart';
import '../services/bank_service.dart';

class ProfessionalAccountScreen extends StatefulWidget {
  const ProfessionalAccountScreen({Key? key}) : super(key: key);

  @override
  State<ProfessionalAccountScreen> createState() => _ProfessionalAccountScreenState();
}

class _ProfessionalAccountScreenState extends State<ProfessionalAccountScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _loading = true;

  // Personal
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  // Professional info
  final _certificationsController = TextEditingController();
  final _educationController = TextEditingController();

  // Bank
  final _bankController = TextEditingController();
  final _accountController = TextEditingController();
  final _pixController = TextEditingController();

  // History (mock)
  final List<Map<String, String>> _history = const [
    {'client': 'Family: Nguyen', 'date': '2025-09-20', 'details': 'Per hour (4h)'},
    {'client': 'Family: Patel', 'date': '2025-09-10', 'details': 'Per day'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _load();
  }

  Future<void> _load() async {
    final s = await SettingsService.loadSettings();
    final b = await BankService.loadBankInfo();
    _nameController.text = (s['name'] ?? '') as String;
    _emailController.text = (s['email'] ?? '') as String;
    _phoneController.text = (s['phone'] ?? '') as String;
    _certificationsController.text = 'CPR, Nursing Diploma';
    _educationController.text = 'BSN - State University';
    _bankController.text = (b['bank'] ?? '') as String;
    _accountController.text = (b['account'] ?? '') as String;
    _pixController.text = (b['pix'] ?? '') as String;
    setState(() => _loading = false);
  }

  Future<void> _savePersonal() async {
    await SettingsService.saveSettings({
      'name': _nameController.text.trim(),
      'email': _emailController.text.trim(),
      'phone': _phoneController.text.trim(),
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved')));
  }

  Future<void> _saveBank() async {
    await BankService.saveBankInfo({
      'bank': _bankController.text.trim(),
      'account': _accountController.text.trim(),
      'pix': _pixController.text.trim(),
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bank info saved')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Account'),
        bottom: const TabBar(tabs: [
          Tab(text: 'Personal'),
          Tab(text: 'Professional'),
          Tab(text: 'Bank'),
          Tab(text: 'History'),
        ]),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildPersonalTab(),
                _buildProfessionalTab(),
                _buildBankTab(),
                _buildHistoryTab(),
              ],
            ),
    );
  }

  Widget _buildPersonalTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()), keyboardType: TextInputType.emailAddress),
          const SizedBox(height: 12),
          TextField(controller: _phoneController, decoration: const InputDecoration(labelText: 'Phone', border: OutlineInputBorder()), keyboardType: TextInputType.phone),
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _savePersonal, child: const Text('Save'))),
        ],
      ),
    );
  }

  Widget _buildProfessionalTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(controller: _certificationsController, decoration: const InputDecoration(labelText: 'Certifications', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: _educationController, decoration: const InputDecoration(labelText: 'Education & Training', border: OutlineInputBorder())),
          const SizedBox(height: 16),
          const Align(alignment: Alignment.centerLeft, child: Text('Use the Settings and Profile screens to manage additional details.')),
        ],
      ),
    );
  }

  Widget _buildBankTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(controller: _bankController, decoration: const InputDecoration(labelText: 'Bank name', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: _accountController, decoration: const InputDecoration(labelText: 'Account / IBAN', border: OutlineInputBorder())),
          const SizedBox(height: 12),
          TextField(controller: _pixController, decoration: const InputDecoration(labelText: 'PIX key (optional)', border: OutlineInputBorder())),
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _saveBank, child: const Text('Save Bank Info'))),
        ],
      ),
    );
  }

  Widget _buildHistoryTab() {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemBuilder: (_, i) {
        final h = _history[i];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.assignment_turned_in_outlined),
            title: Text(h['client']!),
            subtitle: Text('${h['date']} • ${h['details']}'),
          ),
        );
      },
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemCount: _history.length,
    );
  }
}


