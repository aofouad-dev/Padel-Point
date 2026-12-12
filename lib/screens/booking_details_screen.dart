import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../models/payment.dart';
import '../models/reservation.dart';
import '../services/database_helper.dart';
import '../services/format_helper.dart';
import '../services/session.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/status_chip.dart';

// Details of one booking (Read, Update status, Delete).
// Players can cancel or delete. Admins can also confirm.
class BookingDetailsScreen extends StatefulWidget {
  final Reservation reservation;

  const BookingDetailsScreen({super.key, required this.reservation});

  @override
  State<BookingDetailsScreen> createState() => _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends State<BookingDetailsScreen> {
  late String _status;
  Payment? _payment;

  bool get _isAdmin => Session.currentUser?.role == 'admin';

  @override
  void initState() {
    super.initState();
    _status = widget.reservation.status;
    _loadPayment();
  }

  Future<void> _loadPayment() async {
    final payment =
        await DatabaseHelper.instance.getPayment(widget.reservation.id!);
    if (!mounted) return;
    setState(() {
      _payment = payment;
    });
  }

  Future<void> _changeStatus(String newStatus) async {
    await DatabaseHelper.instance
        .updateReservationStatus(widget.reservation.id!, newStatus);
    if (!mounted) return;
    setState(() {
      _status = newStatus;
    });
    showMessage(context, 'Booking $newStatus');
  }

  Future<void> _deleteBooking() async {
    final confirmed = await showDeleteDialog(
      context,
      'Delete booking?',
      'This booking and its payment will be deleted. This cannot be undone.',
    );
    if (!confirmed) return;

    await DatabaseHelper.instance.deleteReservation(widget.reservation.id!);
    if (!mounted) return;
    showMessage(context, 'Booking deleted');
    Navigator.pop(context);
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(label, style: const TextStyle(color: Colors.grey)),
      subtitle: Text(
        value,
        style: const TextStyle(fontSize: 17, color: Colors.black87),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final booking = widget.reservation;

    return Scaffold(
      appBar: AppBar(title: const Text('Booking Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  booking.courtName ?? 'Court',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                StatusChip(status: _status),
              ],
            ),
            const SizedBox(height: 8),
            if (_isAdmin)
              _infoRow(Icons.person, 'Player', booking.userName ?? ''),
            _infoRow(Icons.calendar_today, 'Date', booking.date),
            _infoRow(Icons.schedule, 'Time',
                '${booking.startTime} - ${booking.endTime}'),
            _infoRow(Icons.payments, 'Total', formatPrice(booking.totalPrice)),
            _infoRow(
              Icons.credit_card,
              'Payment',
              _payment == null
                  ? 'Not paid'
                  : '${capitalize(_payment!.method)} - ${formatPrice(_payment!.amount)}',
            ),
            const SizedBox(height: 24),
            // Only the admin confirms a pending booking
            if (_isAdmin && _status == 'pending') ...[
              ElevatedButton.icon(
                onPressed: () => _changeStatus('confirmed'),
                icon: const Icon(Icons.check),
                label: const Text('Confirm Booking'),
              ),
              const SizedBox(height: 12),
            ],
            if (_status != 'cancelled') ...[
              OutlinedButton.icon(
                onPressed: () => _changeStatus('cancelled'),
                icon: const Icon(Icons.close),
                label: const Text('Cancel Booking'),
              ),
              const SizedBox(height: 12),
            ],
            OutlinedButton.icon(
              onPressed: _deleteBooking,
              style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
              icon: const Icon(Icons.delete),
              label: const Text('Delete Booking'),
            ),
          ],
        ),
      ),
    );
  }
}
