import 'package:flutter/material.dart';

import '../models/reservation.dart';
import '../services/database_helper.dart';
import '../services/format_helper.dart';
import '../theme/app_colors.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/kpi_card.dart';
import '../widgets/status_chip.dart';

// Admin tab: overview numbers + recent bookings (Figma "04 · Admin Dashboard")
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  Map<String, num> _stats = {};
  List<Reservation> _recentBookings = [];
  String _filter = 'all';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final stats = await DatabaseHelper.instance.getDashboardStats();
      final bookings =
          await DatabaseHelper.instance.getAllReservations(status: _filter);
      if (!mounted) return;
      setState(() {
        _stats = stats;
        _recentBookings = bookings.take(5).toList(); // only the latest 5
      });
    } catch (error) {
      if (!mounted) return;
      showMessage(context, 'Could not load the dashboard', isError: true);
    } finally {
      // Hide the spinner whether loading worked or failed
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Quick confirm / cancel from the list
  Future<void> _changeStatus(Reservation booking, String status) async {
    try {
      await DatabaseHelper.instance
          .updateReservationStatus(booking.id!, status);
      if (!mounted) return;
      showMessage(context, 'Booking $status');
      _loadData();
    } catch (error) {
      if (!mounted) return;
      showMessage(context, 'Could not update the booking', isError: true);
    }
  }

  Future<void> _openDetails(Reservation booking) async {
    await Navigator.pushNamed(context, '/booking-details', arguments: booking);
    _loadData();
  }

  Widget _filterChip(String value) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(capitalize(value)),
        selected: _filter == value,
        onSelected: (_) {
          setState(() {
            _filter = value;
          });
          _loadData();
        },
      ),
    );
  }

  Widget _bookingRow(Reservation booking) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: () => _openDetails(booking),
        title: Row(
          children: [
            Expanded(
              child: Text(
                booking.userName ?? '',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            StatusChip(status: booking.status),
          ],
        ),
        subtitle: Text(
          '${booking.courtName}\n${booking.date}, '
          '${booking.startTime}–${booking.endTime} · ${formatPrice(booking.totalPrice)}',
        ),
        isThreeLine: true,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (booking.status == 'pending')
              IconButton(
                tooltip: 'Confirm',
                icon: const Icon(Icons.check_circle_outline,
                    color: AppColors.primary),
                onPressed: () => _changeStatus(booking, 'confirmed'),
              ),
            if (booking.status != 'cancelled')
              IconButton(
                tooltip: 'Cancel',
                icon: const Icon(Icons.cancel_outlined, color: Colors.red),
                onPressed: () => _changeStatus(booking, 'cancelled'),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              '${formatLongDate(DateTime.now())} · Overview',
              style: const TextStyle(color: AppColors.grey),
            ),
            const SizedBox(height: 12),
            // ---------- KPI boxes ----------
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.45,
              children: [
                KpiCard(
                  icon: Icons.calendar_today,
                  label: 'Bookings today',
                  value: '${_stats['bookingsToday']}',
                  note: '${_stats['pending']} pending in total',
                ),
                KpiCard(
                  icon: Icons.credit_card,
                  label: 'Revenue',
                  value: formatPrice((_stats['revenue'] ?? 0).toDouble()),
                  note: 'Paid, not cancelled',
                ),
                KpiCard(
                  icon: Icons.people_outline,
                  label: 'Players',
                  value: '${_stats['players']}',
                  note: 'Registered accounts',
                ),
                KpiCard(
                  icon: Icons.sports_tennis,
                  label: 'Courts',
                  value: '${_stats['courts']}',
                  note: 'Available to book',
                ),
              ],
            ),
            const SizedBox(height: 24),
            // ---------- Recent bookings ----------
            const Text(
              'Recent bookings',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
            const Text(
              'Confirm, cancel or review reservations',
              style: TextStyle(color: AppColors.grey),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _filterChip('all'),
                _filterChip('pending'),
                _filterChip('cancelled'),
              ],
            ),
            const SizedBox(height: 8),
            if (_recentBookings.isEmpty)
              const SizedBox(
                height: 200,
                child: EmptyState(
                  icon: Icons.event_busy,
                  message: 'No bookings here',
                ),
              )
            else
              ..._recentBookings.map((booking) => _bookingRow(booking)),
          ],
        ),
      ),
    );
  }
}
