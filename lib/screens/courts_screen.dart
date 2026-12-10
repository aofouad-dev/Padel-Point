import 'package:flutter/material.dart';

import '../models/court.dart';
import '../services/database_helper.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/court_card.dart';
import '../widgets/empty_state.dart';

// Player tab: list of courts with search
class CourtsScreen extends StatefulWidget {
  const CourtsScreen({super.key});

  @override
  State<CourtsScreen> createState() => _CourtsScreenState();
}

class _CourtsScreenState extends State<CourtsScreen> {
  final _searchController = TextEditingController();
  List<Court> _courts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCourts();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Reads the courts from the database, using the search text as a filter
  Future<void> _loadCourts() async {
    try {
      final courts = await DatabaseHelper.instance
          .getCourts(search: _searchController.text.trim());
      if (!mounted) return;
      setState(() => _courts = courts);
    } catch (error) {
      if (!mounted) return;
      showMessage(context, 'Could not load the courts', isError: true);
    } finally {
      // Hide the spinner whether loading worked or failed
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Find a Court')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search by name, city or district',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (_) => _loadCourts(),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _courts.isEmpty
                    ? const EmptyState(
                        icon: Icons.search_off,
                        message: 'No courts found',
                      )
                    : ListView.builder(
                        itemCount: _courts.length,
                        itemBuilder: (context, index) {
                          final court = _courts[index];
                          return CourtCard(
                            court: court,
                            // Pass the court to the details screen
                            onTap: () => Navigator.pushNamed(
                              context,
                              '/court-details',
                              arguments: court,
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
