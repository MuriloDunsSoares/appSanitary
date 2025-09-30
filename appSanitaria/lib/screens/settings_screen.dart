import 'package:flutter/material.dart';
import '../services/settings_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Profile
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  // Notifications
  bool _push = true;
  bool _emailAlerts = true;
  bool _sms = false;

  // Password
  final _currentPassController = TextEditingController();
  final _newPassController = TextEditingController();
  final _confirmPassController = TextEditingController();

  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _load();
  }

  Future<void> _load() async {
    final s = await SettingsService.loadSettings();
    _nameController.text = (s['name'] ?? '') as String;
    _emailController.text = (s['email'] ?? '') as String;
    _phoneController.text = (s['phone'] ?? '') as String;
    _push = (s['push'] ?? true) as bool;
    _emailAlerts = (s['emailAlerts'] ?? true) as bool;
    _sms = (s['sms'] ?? false) as bool;
    setState(() => _loading = false);
  }

  Future<void> _saveProfile() async {
    await SettingsService.saveSettings({
      'name': _nameController.text.trim(),
      'email': _emailController.text.trim(),
      'phone': _phoneController.text.trim(),
      'push': _push,
      'emailAlerts': _emailAlerts,
      'sms': _sms,
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile saved')));
  }

  Future<void> _saveNotifications() async {
    await SettingsService.saveSettings({
      'name': _nameController.text.trim(),
      'email': _emailController.text.trim(),
      'phone': _phoneController.text.trim(),
      'push': _push,
      'emailAlerts': _emailAlerts,
      'sms': _sms,
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Notification preferences saved')));
  }

  Future<void> _changePassword() async {
    final current = _currentPassController.text;
    final newP = _newPassController.text;
    final confirm = _confirmPassController.text;
    if (newP.length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('New password must be at least 8 characters')));
      return;
    }
    if (newP != confirm) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Passwords do not match')));
      return;
    }
    final ok = await SettingsService.changePassword(currentPassword: current, newPassword: newP);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Current password incorrect')));
      return;
    }
    _currentPassController.clear();
    _newPassController.clear();
    _confirmPassController.clear();
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password changed')));
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _currentPassController.dispose();
    _newPassController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        bottom: const TabBar(
          tabs: [
            Tab(text: 'Profile'),
            Tab(text: 'Notifications'),
            Tab(text: 'Password'),
            Tab(text: 'Legal'),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildProfileTab(),
                _buildNotificationsTab(),
                _buildPasswordTab(),
                _buildLegalTab(),
              ],
            ),
    );
  }

  Widget _buildProfileTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Phone', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saveProfile,
              child: const Text('Save'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          SwitchListTile(
            title: const Text('Push notifications'),
            value: _push,
            onChanged: (v) => setState(() => _push = v),
          ),
          SwitchListTile(
            title: const Text('Email alerts'),
            value: _emailAlerts,
            onChanged: (v) => setState(() => _emailAlerts = v),
          ),
          SwitchListTile(
            title: const Text('SMS messages'),
            value: _sms,
            onChanged: (v) => setState(() => _sms = v),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _saveNotifications,
              child: const Text('Save Preferences'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPasswordTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          TextField(
            controller: _currentPassController,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Current password', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _newPassController,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'New password', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _confirmPassController,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Confirm new password', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _changePassword,
              child: const Text('Change Password'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegalTab() {
    return ListView(
      padding: const EdgeInsets.all(8),
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.description),
            title: const Text('Terms of Use'),
            onTap: () => _openDoc(context, 'Terms of Use', _termsText),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.privacy_tip),
            title: const Text('Privacy Policy'),
            onTap: () => _openDoc(context, 'Privacy Policy', _privacyText),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Help & Support'),
            onTap: () => _openDoc(context, 'Help & Support', _helpText),
          ),
        ),
      ],
    );
  }

  void _openDoc(BuildContext context, String title, String content) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(title)),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Text(content),
          ),
        ),
      ),
    );
  }
}

const String _termsText = 'These are placeholder Terms of Use. Replace with your legal content.';
const String _privacyText = 'This is a placeholder Privacy Policy. Replace with your legal content.';
const String _helpText = 'For help, contact support@example.com or open the support chat.';


