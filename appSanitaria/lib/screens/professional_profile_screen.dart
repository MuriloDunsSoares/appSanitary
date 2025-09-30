import 'package:flutter/material.dart';

class ProfessionalProfileScreen extends StatefulWidget {
  final String name;
  final String title;
  final String? photoUrl;
  final double rating;
  final String? location;
  final String? availabilityText;
  final double price;
  final String rateUnit;
  final String? bio;
  final List<String>? certifications;
  final List<String>? specializations;
  final int? yearsExperience;
  final List<String>? institutions;
  final List<String>? services;
  final double? pricePerHour;
  final double? pricePerDay;
  final double? pricePerWeek;
  final List<_Review>? reviews;

  const ProfessionalProfileScreen({
    Key? key,
    required this.name,
    required this.title,
    this.photoUrl,
    required this.rating,
    this.location,
    this.availabilityText,
    required this.price,
    required this.rateUnit,
    this.bio,
    this.certifications,
    this.specializations,
    this.yearsExperience,
    this.institutions,
    this.services,
    this.pricePerHour,
    this.pricePerDay,
    this.pricePerWeek,
    this.reviews,
  }) : super(key: key);

  @override
  State<ProfessionalProfileScreen> createState() => _ProfessionalProfileScreenState();
}

class _ProfessionalProfileScreenState extends State<ProfessionalProfileScreen> {
  bool _expandedBio = false;

  @override
  Widget build(BuildContext context) {
    final bio = widget.bio ?? 'Experienced caregiver with a passion for providing high-quality, compassionate support. Skilled in medication management, daily living assistance, and post-surgery care. Known for reliability, clear communication, and patient-centered service.';
    final certifications = widget.certifications ?? const ['CPR', 'First Aid', 'Nursing Diploma'];
    final specializations = widget.specializations ?? const ['Elderly Care', 'Post-surgery Recovery', 'Medication Management'];
    final years = widget.yearsExperience ?? 5;
    final institutions = widget.institutions ?? const ['Valley Medical Center', 'Community Health Clinic'];
    final services = widget.services ?? const ['Bathing & Hygiene', 'Medication Reminders', 'Meal Preparation', 'Companionship'];
    final pHour = widget.pricePerHour ?? (widget.rateUnit.contains('hour') ? widget.price : 45);
    final pDay = widget.pricePerDay ?? (widget.rateUnit.contains('day') ? widget.price : 300);
    final pWeek = widget.pricePerWeek ?? 1500;
    final reviews = widget.reviews ?? const [
      _Review(reviewer: 'Alex M.', stars: 5, comment: 'Fantastic caregiver. Punctual and very caring.'),
      _Review(reviewer: 'Anonymous', stars: 4, comment: 'Great experience, very professional.'),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 48,
                    backgroundImage: widget.photoUrl != null ? NetworkImage(widget.photoUrl!) : null,
                    child: widget.photoUrl == null ? const Icon(Icons.person, size: 48) : null,
                  ),
                  const SizedBox(height: 12),
                  Text(widget.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(widget.title, style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 18),
                      const SizedBox(width: 4),
                      Text(widget.rating.toStringAsFixed(1)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (widget.location != null) Text(widget.location!, style: const TextStyle(color: Colors.grey)),
                  if (widget.availabilityText != null) Text(widget.availabilityText!, style: const TextStyle(color: Colors.grey)),
                ],
              ),
            ),

            const SizedBox(height: 16),

            const Text('About', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            AnimatedCrossFade(
              firstChild: Text(bio, maxLines: 3, overflow: TextOverflow.ellipsis),
              secondChild: Text(bio),
              crossFadeState: _expandedBio ? CrossFadeState.showSecond : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 200),
            ),
            TextButton(
              onPressed: () => setState(() => _expandedBio = !_expandedBio),
              child: Text(_expandedBio ? 'Read less' : 'Read more'),
            ),

            const SizedBox(height: 8),

            const Text('Certifications & Specializations', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ...certifications.map((c) => Chip(label: Text(c))),
                ...specializations.map((s) => Chip(label: Text(s), backgroundColor: Colors.blue.withOpacity(0.08))),
              ],
            ),

            const SizedBox(height: 16),
            const Text('Experience', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('$years years total experience'),
            const SizedBox(height: 4),
            ...institutions.map((i) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.local_hospital, size: 18, color: Colors.grey),
                  title: Text(i),
                )),

            const SizedBox(height: 16),
            const Text('Services Offered', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...services.map((s) => Row(
                  children: [
                    const Icon(Icons.check, size: 16, color: Colors.green),
                    const SizedBox(width: 6),
                    Expanded(child: Text(s)),
                  ],
                )),

            const SizedBox(height: 16),
            const Text('Pricing', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                _pricePill('\$${pHour.toStringAsFixed(0)} / hour'),
                const SizedBox(width: 8),
                _pricePill('\$${pDay.toStringAsFixed(0)} / day'),
                const SizedBox(width: 8),
                _pricePill('\$${pWeek.toStringAsFixed(0)} / week'),
              ],
            ),

            const SizedBox(height: 16),
            const Text('Reviews', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...reviews.map((r) => Card(
                  child: ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(r.reviewer),
                    subtitle: Text(r.comment),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 16),
                        const SizedBox(width: 4),
                        Text(r.stars.toStringAsFixed(1)),
                      ],
                    ),
                  ),
                )),

            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushNamed(
                    '/booking',
                    arguments: {
                      'name': widget.name,
                      'pricePerHour': widget.pricePerHour ?? (widget.rateUnit.contains('hour') ? widget.price : 45),
                      'pricePerDay': widget.pricePerDay ?? (widget.rateUnit.contains('day') ? widget.price : 300),
                      'pricePerWeek': widget.pricePerWeek ?? 1500,
                    },
                  );
                },
                child: const Text('Hire'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pricePill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text),
    );
  }
}

class _Review {
  final String reviewer;
  final double stars;
  final String comment;
  const _Review({required this.reviewer, required this.stars, required this.comment});
}


