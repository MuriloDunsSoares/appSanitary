import 'package:flutter/material.dart';

class ProfessionalHomeScreen extends StatelessWidget {
  const ProfessionalHomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Mock summary data
    final int profileViews = 42;
    final int requests = 7;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            tooltip: 'My Services',
            icon: const Icon(Icons.dashboard_customize),
            onPressed: () => Navigator.of(context).pushNamed('/dashboard/professional'),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).pushNamed('/settings'),
          ),
          IconButton(
            tooltip: 'My Account',
            icon: const Icon(Icons.account_circle),
            onPressed: () => Navigator.of(context).pushNamed('/account/professional'),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Weekly Summary
              Row(
                children: [
                  Expanded(child: _MetricCard(title: 'Profile Views', value: profileViews.toString(), icon: Icons.visibility)),
                  const SizedBox(width: 12),
                  Expanded(child: _MetricCard(title: 'Requests', value: requests.toString(), icon: Icons.mail_outline)),
                ],
              ),

              const SizedBox(height: 24),

              const Text(
                'Quick Access',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: const [
                  _ShortcutTile(icon: Icons.edit, label: 'Edit Profile'),
                  _ShortcutTile(icon: Icons.calendar_today, label: 'View Schedule'),
                  _ShortcutTile(icon: Icons.message, label: 'Messages', route: '/chat', args: {
                    'conversationId': 'demo-1',
                    'youLabel': 'Caregiver',
                    'otherLabel': 'Family',
                  }),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  const _MetricCard({Key? key, required this.title, required this.value, required this.icon}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Icon(icon, color: Theme.of(context).colorScheme.onPrimaryContainer),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 4),
                  Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShortcutTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? route;
  final Map<String, dynamic>? args;
  const _ShortcutTile({Key? key, required this.icon, required this.label, this.route, this.args}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          if (route != null) {
            Navigator.of(context).pushNamed(route!, arguments: args);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$label tapped')));
          }
        },
        child: Ink(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 28),
              const SizedBox(height: 8),
              Text(label, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}


