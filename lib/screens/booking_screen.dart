import 'package:flutter/material.dart';

import '../models/court.dart';
import '../models/reservation.dart';
import '../services/database_helper.dart';
import '../services/format_helper.dart';
import '../services/session.dart';
import '../theme/app_colors.dart';
import '../widgets/confirm_dialog.dart';

// Book a court (Figma "03 · Player – Book a Court").
// 1. pick a day, 2. pick one or more hour slots, 3. pick payment, confirm.
// Saves a Reservation and its Payment.
class BookingScreen extends StatefulWidget {
  final Court court;

  const BookingScreen({super.key, required this.court});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  // One-hour slots from 08:00 to 23:00 (the last slot is 22:00 - 23:00)
  final List<int> _slotHours = List.generate(15, (index) => 8 + index);

  late List<DateTime> _days; // the next 14 days
  late DateTime _selectedDay;
  List<Map<String, dynamic>> _bookedTimes = [];

  // The selected slots are always next to each other: from _firstSlot to _lastSlot
  int? _firstSlot;
  int? _lastSlot;
  String _paymentMethod = 'cash';

  // true while the booking is being saved (disables the button)
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    _days = List.generate(14, (index) => today.add(Duration(days: index)));
    _selectedDay = _days.first;
    _loadBookedTimes();
  }

  // Reads which times are already booked on the selected day
  Future<void> _loadBookedTimes() async {
    try {
      final booked = await DatabaseHelper.instance
          .getBookedTimes(widget.court.id!, formatDate(_selectedDay));
      if (!mounted) return;
      setState(() {
        _bookedTimes = booked;
        _firstSlot = null;
        _lastSlot = null;
      });
    } catch (error) {
      if (!mounted) return;
      showMessage(context, 'Could not load the booked times', isError: true);
    }
  }

  String _hourText(int hour) => '${hour.toString().padLeft(2, '0')}:00';

  // A slot is booked if any active booking overlaps it
  bool _isBooked(int hour) {
    final start = _hourText(hour);
    final end = _hourText(hour + 1);
    return _bookedTimes.any((booking) =>
        (booking['S_Time'] as String).compareTo(end) < 0 &&
        (booking['E_Time'] as String).compareTo(start) > 0);
  }

  bool _isPast(int hour) {
    final slotTime = DateTime(
        _selectedDay.year, _selectedDay.month, _selectedDay.day, hour);
    return slotTime.isBefore(DateTime.now());
  }

  bool _isSelected(int index) {
    return _firstSlot != null && index >= _firstSlot! && index <= _lastSlot!;
  }

  void _onSlotTap(int index) {
    setState(() {
      if (_firstSlot == null) {
        _firstSlot = index; // first selection
        _lastSlot = index;
      } else if (index == _lastSlot! + 1) {
        _lastSlot = index; // extend to the right
      } else if (index == _firstSlot! - 1) {
        _firstSlot = index; // extend to the left
      } else if (_firstSlot == _lastSlot && index == _firstSlot) {
        _firstSlot = null; // tap the only selected slot again = unselect
        _lastSlot = null;
      } else {
        _firstSlot = index; // start a new selection
        _lastSlot = index;
      }
    });
  }

  int get _hours => _firstSlot == null ? 0 : _lastSlot! - _firstSlot! + 1;
  double get _totalPrice => _hours * widget.court.pricePerHour;
  String get _startTime => _hourText(_slotHours[_firstSlot!]);
  String get _endTime => _hourText(_slotHours[_lastSlot!] + 1);

  Future<void> _confirmBooking() async {
    // Validation: at least one slot must be selected
    if (_firstSlot == null) {
      showMessage(context, 'Please select at least one time slot',
          isError: true);
      return;
    }

    final date = formatDate(_selectedDay);

    // Disable the button so a double tap can't book twice
    setState(() => _isSaving = true);
    try {
      // Check again in case someone booked meanwhile
      final available = await DatabaseHelper.instance
          .isCourtAvailable(widget.court.id!, date, _startTime, _endTime);
      if (!mounted) return;
      if (!available) {
        showMessage(context, 'This court is already booked at that time',
            isError: true);
        _loadBookedTimes();
        return;
      }

      final reservation = Reservation(
        courtId: widget.court.id!,
        userId: Session.currentUser!.id!,
        date: date,
        startTime: _startTime,
        endTime: _endTime,
        status: 'pending',
        totalPrice: _totalPrice,
      );
      await DatabaseHelper.instance
          .insertReservation(reservation, _paymentMethod);
      if (!mounted) return;

      showMessage(context, 'Court booked successfully!');
      // Go back to the home screen (closes booking + details)
      Navigator.popUntil(context, ModalRoute.withName('/player-home'));
    } catch (error) {
      if (!mounted) return;
      showMessage(context, 'Could not save your booking, please try again',
          isError: true);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // ---------------- small building blocks ----------------

  // White rounded box used for every section
  Widget _section({required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }

  Widget _sectionTitle(IconData icon, String title, {Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  Widget _iconText(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.grey),
          const SizedBox(width: 6),
          Expanded(
            child: Text(text, style: const TextStyle(color: AppColors.grey)),
          ),
        ],
      ),
    );
  }

  Widget _legend(Color color, String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
              border: Border.all(color: AppColors.border),
            ),
          ),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(fontSize: 12, color: AppColors.grey)),
        ],
      ),
    );
  }

  Widget _dayChip(DateTime day) {
    final isSelected = day == _selectedDay;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedDay = day;
        });
        _loadBookedTimes();
      },
      child: Container(
        width: 58,
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              weekDayNames[day.weekday - 1],
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? Colors.white70 : AppColors.grey,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${day.day}',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : AppColors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _slotTile(int index) {
    final hour = _slotHours[index];
    final isUnavailable = _isBooked(hour) || _isPast(hour);
    final isSelected = _isSelected(index);

    String subtitle = formatPrice(widget.court.pricePerHour);
    if (_isBooked(hour)) subtitle = 'Booked';
    if (!_isBooked(hour) && _isPast(hour)) subtitle = 'Passed';
    if (isSelected) subtitle = 'Selected';

    Color background = Colors.white;
    Color textColor = AppColors.text;
    if (isSelected) {
      background = AppColors.primary;
      textColor = Colors.white;
    } else if (isUnavailable) {
      background = AppColors.background;
      textColor = Colors.black26;
    }

    return GestureDetector(
      onTap: isUnavailable ? null : () => _onSlotTap(index),
      child: Container(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${_hourText(hour)} – ${_hourText(hour + 1)}',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11,
                color: isSelected ? Colors.white70 : textColor.withAlpha(150),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.grey)),
          Text(
            value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: AppColors.text,
            ),
          ),
        ],
      ),
    );
  }

  Widget _paymentOption(
      String method, IconData icon, String title, String subtitle) {
    final isSelected = _paymentMethod == method;
    return GestureDetector(
      onTap: () {
        setState(() {
          _paymentMethod = method;
        });
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.light : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected ? AppColors.primary : AppColors.grey,
            ),
            const SizedBox(width: 10),
            Icon(icon, color: AppColors.text),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(subtitle,
                      style:
                          const TextStyle(fontSize: 12, color: AppColors.grey)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final court = widget.court;

    return Scaffold(
      appBar: AppBar(title: const Text('Book a Court')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ---------- Court details ----------
          _section(
            child: Row(
              children: [
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: AppColors.dark,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.sports_tennis,
                      size: 44, color: Colors.white),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        court.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.text,
                        ),
                      ),
                      _iconText(Icons.place_outlined,
                          '${court.district}, ${court.city}'),
                      _iconText(Icons.sell_outlined,
                          '${formatPrice(court.pricePerHour)} / hour'),
                      _iconText(Icons.access_time, 'Open 08:00 – 23:00'),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ---------- 1. Select a date ----------
          _section(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle(
                  Icons.calendar_today,
                  '1. Select a date',
                  trailing: Text(
                    '${monthNames[_selectedDay.month - 1]} ${_selectedDay.year}',
                    style: const TextStyle(color: AppColors.grey),
                  ),
                ),
                SizedBox(
                  height: 70,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: _days.map((day) => _dayChip(day)).toList(),
                  ),
                ),
              ],
            ),
          ),

          // ---------- 2. Select time slots ----------
          _section(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle(Icons.schedule, '2. Select time slots'),
                Row(
                  children: [
                    _legend(Colors.white, 'Available'),
                    _legend(AppColors.primary, 'Selected'),
                    _legend(AppColors.background, 'Booked'),
                  ],
                ),
                const SizedBox(height: 12),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 1.9,
                  ),
                  itemCount: _slotHours.length,
                  itemBuilder: (context, index) => _slotTile(index),
                ),
              ],
            ),
          ),

          // ---------- Booking summary ----------
          _section(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Booking summary',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 8),
                _summaryRow('Court', court.name),
                _summaryRow('Location', court.district),
                _summaryRow('Date', formatLongDate(_selectedDay)),
                _summaryRow(
                    'Time', _hours == 0 ? '-' : '$_startTime – $_endTime'),
                _summaryRow('Duration',
                    _hours == 1 ? '1 hour' : '$_hours hours'),
                const Divider(height: 24),
                _summaryRow(
                  '${formatPrice(court.pricePerHour)} × $_hours',
                  formatPrice(_totalPrice),
                ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    Text(
                      formatPrice(_totalPrice),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text('Payment method',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                _paymentOption('cash', Icons.payments_outlined,
                    'Cash at the court', 'Pay when you arrive'),
                _paymentOption('credit', Icons.credit_card,
                    'Credit / debit card', 'Visa, Mastercard'),
                _paymentOption('wallet', Icons.account_balance_wallet_outlined,
                    'Mobile wallet', 'Vodafone Cash, InstaPay'),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: _isSaving ? null : _confirmBooking,
                  child: _isSaving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_hours == 0
                          ? 'Confirm booking'
                          : 'Confirm booking · ${formatPrice(_totalPrice)}'),
                ),
                const SizedBox(height: 12),
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.lock_outline, size: 14, color: AppColors.grey),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'Your booking stays pending until the court confirms it. '
                        'You can cancel it from My Bookings.',
                        style: TextStyle(fontSize: 12, color: AppColors.grey),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
