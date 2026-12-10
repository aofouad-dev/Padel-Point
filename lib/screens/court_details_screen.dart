import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../models/court.dart';
import '../services/format_helper.dart';

// Shows one court. The court comes from the route arguments.
class CourtDetailsScreen extends StatelessWidget {
  const CourtDetailsScreen({super.key});

  Widget _infoRow(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(label, style: const TextStyle(color: Colors.grey)),
      subtitle: Text(
        value,
        style: const TextStyle(fontSize: 18, color: Colors.black87),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final court = ModalRoute.of(context)!.settings.arguments as Court;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(court.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 180,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.sports_tennis,
                  size: 90, color: Colors.white),
            ),
            const SizedBox(height: 16),
            Text(court.name, style: text.headlineSmall),
            _infoRow(Icons.location_city, 'City', court.city),
            _infoRow(Icons.place, 'District', court.district),
            _infoRow(Icons.payments, 'Price',
                '${formatPrice(court.pricePerHour)} / hour'),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () =>
                  Navigator.pushNamed(context, '/booking', arguments: court),
              icon: const Icon(Icons.calendar_month),
              label: const Text('Book this Court'),
            ),
          ],
        ),
      ),
    );
  }
}
