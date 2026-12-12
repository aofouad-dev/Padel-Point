import 'package:flutter/material.dart';

import '../models/reservation.dart';
import '../services/database_helper.dart';
import '../services/format_helper.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/reservation_tile.dart';

// Admin tab: every booking, with a filter by status
class AdminBookingsScreen extends StatefulWidget {
  const AdminBookingsScreen({super.key});

  @override
  State<AdminBookingsScreen> createState() => _AdminBookingsScreenState();
}

class _AdminBookingsScreenState extends State<AdminBookingsScreen> {
  final List<String> _filters = ['all', 'pending', 'confirmed', 'cancelled'];
  String _selectedFilter = 'all';
  List<Reservation> _bookings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    try {
      final bookings = await DatabaseHelper.instance
          .getAllReservations(status: _selectedFilter);
      if (!mounted) return;
      setState(() => _bookings = bookings);
    } catch (error) {
      if (!mounted) return;
      showMessage(context, 'Could not load the bookings', isError: true);
    } finally {
      // Hide the spinner whether loading worked or failed
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openDetails(Reservation reservation) async {
    await Navigator.pushNamed(context, '/booking-details',
        arguments: reservation);
    _loadBookings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('All Bookings')),
      body: Column(
        children: [
          // Filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: _filters.map((filter) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(capitalize(filter)),
                    selected: _selectedFilter == filter,
                    onSelected: (_) {
                      setState(() {
                        _selectedFilter = filter;
                      });
                      _loadBookings();
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _bookings.isEmpty
                    ? const EmptyState(
                        icon: Icons.event_busy,
                        message: 'No bookings here',
                      )
                    : ListView.builder(
                        itemCount: _bookings.length,
                        itemBuilder: (context, index) {
                          final booking = _bookings[index];
                          return ReservationTile(
                            reservation: booking,
                            showUserName: true,
                            onTap: () => _openDetails(booking),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
