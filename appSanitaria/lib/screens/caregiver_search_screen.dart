import 'package:flutter/material.dart';
import '../widgets/professional_ad_card.dart';

class CaregiverSearchScreen extends StatefulWidget {
  const CaregiverSearchScreen({Key? key}) : super(key: key);

  @override
  State<CaregiverSearchScreen> createState() => _CaregiverSearchScreenState();
}

class _CaregiverSearchScreenState extends State<CaregiverSearchScreen> {
  final TextEditingController _queryController = TextEditingController();
  RangeValues _priceRange = const RangeValues(20, 100);
  final Set<String> _certs = {};
  double _minYears = 0;
  double _minRating = 0;
  DateTime? _selectedDate;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;

  final List<_Pro> _allPros = [
    _Pro(name: 'Alice Gomez', title: 'Nursing Technician', rating: 4.8, price: 45, rateUnit: 'per hour', location: 'San Jose, CA', certifications: const ['CPR', 'Nursing'], years: 6, specialties: const ['nursing', 'elderly care'], hospital: 'Valley Medical'),
    _Pro(name: 'Brian Lee', title: 'Elderly Caregiver', rating: 4.6, price: 30, rateUnit: 'per day', location: 'Daly City, CA', certifications: const ['CPR'], years: 3, specialties: const ['elderly care'], hospital: 'Peninsula Health'),
    _Pro(name: 'Carla Rossi', title: 'Registered Nurse', rating: 4.9, price: 70, rateUnit: 'per hour', location: 'Oakland, CA', certifications: const ['Nursing', 'CPR'], years: 8, specialties: const ['nursing', 'pediatric'], hospital: 'Alta Bates'),
  ];

  List<_Pro> get _filtered {
    final q = _queryController.text.toLowerCase();
    return _allPros.where((p) {
      final matchesQuery = q.isEmpty ||
          p.name.toLowerCase().contains(q) ||
          p.title.toLowerCase().contains(q) ||
          p.specialties.any((s) => s.toLowerCase().contains(q)) ||
          p.hospital.toLowerCase().contains(q);

      final withinPrice = p.price >= _priceRange.start && p.price <= _priceRange.end;
      final meetsYears = p.years >= _minYears;
      final meetsRating = p.rating >= _minRating;
      final meetsCerts = _certs.isEmpty || _certs.every((c) => p.certifications.contains(c));

      // Availability is mocked: we treat everyone available unless a date/time is set,
      // then require min years >= 1 as a pretend availability rule
      final meetsAvailability = _selectedDate == null || p.years >= 1;

      return matchesQuery && withinPrice && meetsYears && meetsRating && meetsCerts && meetsAvailability;
    }).toList();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickStartTime() async {
    final picked = await showTimePicker(context: context, initialTime: _startTime ?? TimeOfDay.now());
    if (picked != null) setState(() => _startTime = picked);
  }

  Future<void> _pickEndTime() async {
    final picked = await showTimePicker(context: context, initialTime: _endTime ?? TimeOfDay.now());
    if (picked != null) setState(() => _endTime = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search Caregivers')),
      body: Column(
        children: [
          // Search Field
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _queryController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search by name, specialty, or hospital',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),

          // Filters
          ExpansionTile(
            leading: const Icon(Icons.filter_list),
            title: const Text('Filters'),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Price Range'),
                    RangeSlider(
                      values: _priceRange,
                      min: 0,
                      max: 200,
                      divisions: 40,
                      labels: RangeLabels('\$${_priceRange.start.toStringAsFixed(0)}', '\$${_priceRange.end.toStringAsFixed(0)}'),
                      onChanged: (v) => setState(() => _priceRange = v),
                    ),

                    const SizedBox(height: 8),
                    const Text('Certifications'),
                    Wrap(
                      spacing: 8,
                      children: ['CPR', 'Nursing', 'Pediatric']
                          .map((c) => FilterChip(
                                label: Text(c),
                                selected: _certs.contains(c),
                                onSelected: (s) => setState(() {
                                  if (s) {
                                    _certs.add(c);
                                  } else {
                                    _certs.remove(c);
                                  }
                                }),
                              ))
                          .toList(),
                    ),

                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Text('Min. Experience: '),
                        Expanded(
                          child: Slider(
                            value: _minYears,
                            min: 0,
                            max: 20,
                            divisions: 20,
                            label: _minYears.toStringAsFixed(0),
                            onChanged: (v) => setState(() => _minYears = v),
                          ),
                        ),
                      ],
                    ),

                    Row(
                      children: [
                        const Text('Min. Rating: '),
                        Expanded(
                          child: Slider(
                            value: _minRating,
                            min: 0,
                            max: 5,
                            divisions: 10,
                            label: _minRating.toStringAsFixed(1),
                            onChanged: (v) => setState(() => _minRating = v),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),
                    const Text('Availability'),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _pickDate,
                            icon: const Icon(Icons.date_range),
                            label: Text(_selectedDate == null ? 'Choose Date' : _selectedDate!.toLocal().toString().split(' ').first),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _pickStartTime,
                            icon: const Icon(Icons.schedule),
                            label: Text(_startTime == null ? 'Start Time' : _startTime!.format(context)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _pickEndTime,
                            icon: const Icon(Icons.schedule),
                            label: Text(_endTime == null ? 'End Time' : _endTime!.format(context)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Results', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),

          Expanded(
            child: ListView.builder(
              itemCount: _filtered.length,
              itemBuilder: (context, index) {
                final p = _filtered[index];
                return ProfessionalAdCard(
                  name: p.name,
                  title: p.title,
                  photoUrl: null,
                  price: p.price,
                  rateUnit: p.rateUnit,
                  rating: p.rating,
                  location: p.location,
                  availabilityText: _selectedDate == null ? 'Available Now' : 'Available on ${_selectedDate!.toLocal().toString().split(' ').first}',
                  onViewProfile: () {
                    Navigator.of(context).pushNamed('/professional/profile', arguments: {
                      'name': p.name,
                      'title': p.title,
                      'photoUrl': null,
                      'rating': p.rating,
                      'location': p.location,
                      'availabilityText': _selectedDate == null ? 'Available Now' : 'Available on ${_selectedDate!.toLocal().toString().split(' ').first}',
                      'price': p.price,
                      'rateUnit': p.rateUnit,
                    });
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Pro {
  final String name;
  final String title;
  final double rating;
  final double price;
  final String rateUnit;
  final String location;
  final List<String> certifications;
  final int years;
  final List<String> specialties;
  final String hospital;

  const _Pro({
    required this.name,
    required this.title,
    required this.rating,
    required this.price,
    required this.rateUnit,
    required this.location,
    required this.certifications,
    required this.years,
    required this.specialties,
    required this.hospital,
  });
}


