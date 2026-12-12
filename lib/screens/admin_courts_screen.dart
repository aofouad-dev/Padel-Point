import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../models/court.dart';
import '../services/database_helper.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/court_card.dart';
import '../widgets/empty_state.dart';

// Admin tab: manage courts (Create, Read, Update, Delete + search)
class AdminCourtsScreen extends StatefulWidget {
  const AdminCourtsScreen({super.key});

  @override
  State<AdminCourtsScreen> createState() => _AdminCourtsScreenState();
}

class _AdminCourtsScreenState extends State<AdminCourtsScreen> {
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

  // Opens the form. No court = add a new one, a court = edit it.
  Future<void> _openForm({Court? court}) async {
    final saved =
        await Navigator.pushNamed(context, '/court-form', arguments: court);
    if (saved == true) _loadCourts();
  }

  Future<void> _deleteCourt(Court court) async {
    final confirmed = await showDeleteDialog(
      context,
      'Delete ${court.name}?',
      'All bookings for this court will also be deleted. This cannot be undone.',
    );
    if (!confirmed) return;

    await DatabaseHelper.instance.deleteCourt(court.id!);
    if (!mounted) return;
    showMessage(context, '${court.name} deleted');
    _loadCourts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Courts')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Court'),
      ),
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
                        icon: Icons.sports_tennis,
                        message: 'No courts yet.\nTap "Add Court" to add one.',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 80),
                        itemCount: _courts.length,
                        itemBuilder: (context, index) {
                          final court = _courts[index];
                          return CourtCard(
                            court: court,
                            onTap: () => _openForm(court: court),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit,
                                      color: AppColors.primary),
                                  tooltip: 'Edit',
                                  onPressed: () => _openForm(court: court),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.red),
                                  tooltip: 'Delete',
                                  onPressed: () => _deleteCourt(court),
                                ),
                              ],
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
