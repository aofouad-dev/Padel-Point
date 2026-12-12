import 'package:flutter/material.dart';

import '../models/reservation.dart';
import '../services/database_helper.dart';
import '../services/session.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/reservation_tile.dart';

// Player tab: the bookings of the logged-in player
class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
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
          .getUserReservations(Session.currentUser!.id!);
      if (!mounted) return;
      setState(() => _bookings = bookings);
    } catch (error) {
      if (!mounted) return;
      showMessage(context, 'Could not load your bookings', isError: true);
    } finally {
      // Hide the spinner whether loading worked or failed
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _openDetails(Reservation reservation) async {
    await Navigator.pushNamed(context, '/booking-details',
        arguments: reservation);
    _loadBookings(); // refresh, the booking may be cancelled or deleted
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Bookings')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _bookings.isEmpty
              ? const EmptyState(
                  icon: Icons.event_busy,
                  message: 'You have no bookings yet.\nGo to Courts to book one!',
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(top: 8),
                  itemCount: _bookings.length,
                  itemBuilder: (context, index) {
                    final booking = _bookings[index];
                    return ReservationTile(
                      reservation: booking,
                      onTap: () => _openDetails(booking),
                    );
                  },
                ),
    );
  }
}
