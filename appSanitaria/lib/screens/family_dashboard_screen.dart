import 'package:flutter/material.dart';

class FamilyDashboardScreen extends StatelessWidget {
  const FamilyDashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Bookings'),
          bottom: const TabBar(tabs: [
            Tab(text: 'Active'),
            Tab(text: 'History'),
          ]),
        ),
        body: const TabBarView(
          children: [
            _ActiveBookingsTab(),
            _HistoryTab(),
          ],
        ),
      ),
    );
  }
}

class _ActiveBookingsTab extends StatelessWidget {
  const _ActiveBookingsTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final items = const [
      _BookingItem(name: 'Alice Gomez', date: '2025-10-02', time: '10:00 - 13:00', type: 'Per hour', status: 'Confirmed'),
      _BookingItem(name: 'Brian Lee', date: '2025-10-03', time: 'All day', type: 'Per day', status: 'Pending'),
    ];

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemBuilder: (_, i) {
        final b = items[i];
        return Card(
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person)),
            title: Text(b.name),
            subtitle: Text('${b.date} • ${b.time}\n${b.type}'),
            isThreeLine: true,
            trailing: Chip(label: Text(b.status)),
          ),
        );
      },
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemCount: items.length,
    );
  }
}

class _HistoryTab extends StatelessWidget {
  const _HistoryTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final past = const [
      _BookingItem(name: 'Carla Rossi', date: '2025-09-15', time: '09:00 - 12:00', type: 'Per hour', status: 'Completed'),
      _BookingItem(name: 'Brian Lee', date: '2025-09-08', time: 'All day', type: 'Per day', status: 'Completed'),
    ];

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemBuilder: (_, i) {
        final b = past[i];
        return Card(
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.person_outline)),
            title: Text(b.name),
            subtitle: Text('${b.date} • ${b.time}\n${b.type}'),
            isThreeLine: true,
            trailing: TextButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Feedback flow coming soon...')));
              },
              child: const Text('Feedback'),
            ),
          ),
        );
      },
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemCount: past.length,
    );
  }
}

class _BookingItem {
  final String name;
  final String date;
  final String time;
  final String type;
  final String status;
  const _BookingItem({required this.name, required this.date, required this.time, required this.type, required this.status});
}


