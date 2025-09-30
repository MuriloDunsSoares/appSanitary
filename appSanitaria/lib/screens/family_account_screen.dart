import 'package:flutter/material.dart';
import '../services/settings_service.dart';
import '../services/payment_service.dart';
import '../services/contracts_service.dart';

class FamilyAccountScreen extends StatefulWidget {
  const FamilyAccountScreen({Key? key}) : super(key: key);

  @override
  State<FamilyAccountScreen> createState() => _FamilyAccountScreenState();
}

class _FamilyAccountScreenState extends State<FamilyAccountScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _loading = true;

  // Profile
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  // Payments
  List<Map<String, dynamic>> _payments = [];

  // Contracts
  List<Map<String, dynamic>> _active = [];
  List<Map<String, dynamic>> _history = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _load();
  }

  Future<void> _load() async {
    final s = await SettingsService.loadSettings();
    final payments = await PaymentService.loadPayments();
    final active = await ContractsService.loadActive();
    final history = await ContractsService.loadHistory();
    _nameController.text = (s['name'] ?? '') as String;
    _emailController.text = (s['email'] ?? '') as String;
    _phoneController.text = (s['phone'] ?? '') as String;
    _payments = payments;
    _active = active;
    _history = history;
    setState(() => _loading = false);
  }

  Future<void> _saveProfile() async {
    await SettingsService.saveSettings({
      'name': _nameController.text.trim(),
      'email': _emailController.text.trim(),
      'phone': _phoneController.text.trim(),
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved')));
  }

  Future<void> _addPayment() async {
    final controller = TextEditingController();
    final type = ValueNotifier<String>('Card');
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Add Payment Method'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButton<String>(
              value: type.value,
              items: const [
                DropdownMenuItem(value: 'Card', child: Text('Credit/Debit Card')),
                DropdownMenuItem(value: 'PIX', child: Text('PIX')),
                DropdownMenuItem(value: 'Bank', child: Text('Bank Transfer')),
              ],
              onChanged: (v) => type.value = v ?? 'Card',
            ),
            TextField(
              controller: controller,
              decoration: const InputDecoration(hintText: 'Masked number or PIX key'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              setState(() => _payments.add({'type': type.value, 'value': controller.text.trim()}));
              await PaymentService.savePayments(_payments);
              // ignore: use_build_context_synchronously
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Account'),
        bottom: const TabBar(tabs: [
          Tab(text: 'Profile'),
          Tab(text: 'Payments'),
          Tab(text: 'Contracts'),
        ]),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildProfileTab(),
                _buildPaymentsTab(),
                _buildContractsTab(),
              ],
            ),
    );
  }

  Widget _buildProfileTab() {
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
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _saveProfile, child: const Text('Save'))),
        ],
      ),
    );
  }

  Widget _buildPaymentsTab() {
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemBuilder: (_, i) {
              final p = _payments[i];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.payment),
                  title: Text(p['type'] as String? ?? ''),
                  subtitle: Text(p['value'] as String? ?? ''),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      setState(() => _payments.removeAt(i));
                      await PaymentService.savePayments(_payments);
                    },
                  ),
                ),
              );
            },
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemCount: _payments.length,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(width: double.infinity, child: OutlinedButton.icon(onPressed: _addPayment, icon: const Icon(Icons.add), label: const Text('Add Payment Method'))),
        ),
      ],
    );
  }

  Widget _buildContractsTab() {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          const TabBar(tabs: [Tab(text: 'Active'), Tab(text: 'History')]),
          Expanded(
            child: TabBarView(
              children: [
                _contractsList(_active, trailing: (c) => Chip(label: Text((c['status'] ?? 'Active') as String))),
                _contractsList(_history, trailing: (c) => TextButton(onPressed: () {}, child: const Text('Details'))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _contractsList(List<Map<String, dynamic>> items, {required Widget Function(Map<String, dynamic>) trailing}) {
    if (items.isEmpty) {
      return const Center(child: Text('No items'));
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final c = items[i];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.assignment),
            title: Text(c['professional'] as String? ?? 'Caregiver'),
            subtitle: Text('${c['date'] ?? ''} • ${c['type'] ?? ''}'),
            trailing: trailing(c),
          ),
        );
      },
      separatorBuilder: (_, __) => const SizedBox(height: 8),
    );
  }
}


