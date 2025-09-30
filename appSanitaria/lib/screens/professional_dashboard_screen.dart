import 'package:flutter/material.dart';

class ProfessionalDashboardScreen extends StatelessWidget {
  const ProfessionalDashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Services'),
          bottom: const TabBar(tabs: [
            Tab(text: 'Schedule'),
            Tab(text: 'History'),
            Tab(text: 'Earnings'),
          ]),
        ),
        body: const TabBarView(
          children: [
            _ScheduleTab(),
            _ServiceHistoryTab(),
            _EarningsTab(),
          ],
        ),
      ),
    );
  }
}

class _ScheduleTab extends StatelessWidget {
  const _ScheduleTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final upcoming = const [
      _Appointment(client: 'Family: Johnson', date: '2025-10-04', time: '09:00 - 12:00', type: 'Per hour'),
      _Appointment(client: 'Family: Garcia', date: '2025-10-05', time: 'All day', type: 'Per day'),
    ];

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemBuilder: (_, i) {
        final a = upcoming[i];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.event_available),
            title: Text(a.client),
            subtitle: Text('${a.date} • ${a.time}\n${a.type}'),
            isThreeLine: true,
            trailing: IconButton(
              icon: const Icon(Icons.chat_bubble_outline),
              onPressed: () => Navigator.of(context).pushNamed('/chat', arguments: {
                'conversationId': 'demo-1',
                'youLabel': 'Caregiver',
                'otherLabel': 'Family',
              }),
            ),
          ),
        );
      },
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemCount: upcoming.length,
    );
  }
}

class _ServiceHistoryTab extends StatelessWidget {
  const _ServiceHistoryTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final items = const [
      _Appointment(client: 'Family: Nguyen', date: '2025-09-20', time: '10:00 - 14:00', type: 'Per hour'),
      _Appointment(client: 'Family: Patel', date: '2025-09-10', time: 'All day', type: 'Per day'),
    ];

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemBuilder: (_, i) {
        final a = items[i];
        return Card(
          child: ListTile(
            leading: const Icon(Icons.history),
            title: Text(a.client),
            subtitle: Text('${a.date} • ${a.time}\n${a.type}'),
            isThreeLine: true,
          ),
        );
      },
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemCount: items.length,
    );
  }
}

class _EarningsTab extends StatefulWidget {
  const _EarningsTab({Key? key}) : super(key: key);

  @override
  State<_EarningsTab> createState() => _EarningsTabState();
}

class _EarningsTabState extends State<_EarningsTab> {
  String _period = 'Weekly';

  @override
  Widget build(BuildContext context) {
    final total = _period == 'Weekly' ? 680.0 : 2720.0;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('Period: '),
              const SizedBox(width: 8),
              DropdownButton<String>(
                value: _period,
                items: const [
                  DropdownMenuItem(value: 'Weekly', child: Text('Weekly')),
                  DropdownMenuItem(value: 'Monthly', child: Text('Monthly')),
                ],
                onChanged: (v) => setState(() => _period = v ?? 'Weekly'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.attach_money),
              title: const Text('Total Earnings'),
              subtitle: Text('$_period'),
              trailing: Text('\$${total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Breakdown'),
          const SizedBox(height: 8),
          const ListTile(
            dense: true,
            title: Text('Per hour'),
            trailing: Text('\$320'),
          ),
          const ListTile(
            dense: true,
            title: Text('Per day'),
            trailing: Text('\$240'),
          ),
          const ListTile(
            dense: true,
            title: Text('Per week'),
            trailing: Text('\$120'),
          ),
        ],
      ),
    );
  }
}

class _Appointment {
  final String client;
  final String date;
  final String time;
  final String type;
  const _Appointment({required this.client, required this.date, required this.time, required this.type});
}


