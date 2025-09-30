import 'package:flutter/material.dart';

class ProfessionalAdCard extends StatelessWidget {
  final String name;
  final String title;
  final String? photoUrl;
  final double price;
  final String rateUnit; // e.g., per hour, per day
  final double rating; // 0..5
  final String? location;
  final String? availabilityText;
  final VoidCallback onViewProfile;

  const ProfessionalAdCard({
    Key? key,
    required this.name,
    required this.title,
    this.photoUrl,
    required this.price,
    required this.rateUnit,
    required this.rating,
    this.location,
    this.availabilityText,
    required this.onViewProfile,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundImage: photoUrl != null ? NetworkImage(photoUrl!) : null,
                  child: photoUrl == null ? const Icon(Icons.person) : null,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        title,
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildStars(rating, context),
                          const SizedBox(width: 6),
                          Text(rating.toStringAsFixed(1)),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '\$${price.toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      rateUnit,
                      style: const TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                if (location != null) ...[
                  const Icon(Icons.location_on, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      location!,
                      style: const TextStyle(color: Colors.grey),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                if (availabilityText != null) ...[
                  if (location != null) const SizedBox(width: 12),
                  const Icon(Icons.schedule, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      availabilityText!,
                      style: const TextStyle(color: Colors.grey),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),

            const SizedBox(height: 12),

            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton(
                onPressed: onViewProfile,
                child: const Text('View Profile'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStars(double rating, BuildContext context) {
    final int fullStars = rating.floor();
    final bool halfStar = (rating - fullStars) >= 0.5 && fullStars < 5;
    final int emptyStars = 5 - fullStars - (halfStar ? 1 : 0);

    final stars = <Widget>[];
    for (int i = 0; i < fullStars; i++) {
      stars.add(Icon(Icons.star, size: 16, color: Colors.amber[700]));
    }
    if (halfStar) {
      stars.add(Icon(Icons.star_half, size: 16, color: Colors.amber[700]));
    }
    for (int i = 0; i < emptyStars; i++) {
      stars.add(Icon(Icons.star_border, size: 16, color: Colors.amber[700]));
    }
    return Row(children: stars);
  }
}


