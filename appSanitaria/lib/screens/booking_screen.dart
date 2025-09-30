import 'package:flutter/material.dart';

class BookingScreen extends StatefulWidget {
  final String professionalName;
  final double pricePerHour;
  final double pricePerDay;
  final double pricePerWeek;

  const BookingScreen({
    Key? key,
    required this.professionalName,
    required this.pricePerHour,
    required this.pricePerDay,
    required this.pricePerWeek,
  }) : super(key: key);

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

enum ServiceType { perHour, perShift, perDay, perWeek }
enum PaymentMethod { card, pix, bankTransfer }

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();

  // Date/time
  final List<DateTime> _selectedDates = [];
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;

  // Choices
  ServiceType _serviceType = ServiceType.perHour;
  PaymentMethod? _paymentMethod;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        if (!_selectedDates.any((d) => _isSameDay(d, picked))) {
          _selectedDates.add(picked);
          _selectedDates.sort((a, b) => a.compareTo(b));
        }
      });
    }
  }

  Future<void> _pickStartTime() async {
    final picked = await showTimePicker(context: context, initialTime: _startTime ?? TimeOfDay.now());
    if (picked != null) setState(() => _startTime = picked);
  }

  Future<void> _pickEndTime() async {
    final picked = await showTimePicker(context: context, initialTime: _endTime ?? TimeOfDay.now());
    if (picked != null) setState(() => _endTime = picked);
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  double _calculateTotal() {
    switch (_serviceType) {
      case ServiceType.perHour:
        final hours = _hoursBetween(_startTime, _endTime);
        return (hours > 0 ? hours : 0) * widget.pricePerHour * (_selectedDates.isEmpty ? 1 : _selectedDates.length);
      case ServiceType.perShift:
        // Assume a shift is 8 hours for mock logic
        const shiftHours = 8;
        return shiftHours * widget.pricePerHour * (_selectedDates.isEmpty ? 1 : _selectedDates.length);
      case ServiceType.perDay:
        return widget.pricePerDay * (_selectedDates.isEmpty ? 1 : _selectedDates.length);
      case ServiceType.perWeek:
        // If multiple dates selected, approximate weeks by unique weeks count
        final weeks = _selectedDates.isEmpty ? 1 : _uniqueWeekCount(_selectedDates);
        return widget.pricePerWeek * weeks;
    }
  }

  int _uniqueWeekCount(List<DateTime> dates) {
    final keys = dates.map((d) => '${d.year}-${_weekOfYear(d)}').toSet();
    return keys.isEmpty ? 1 : keys.length;
  }

  int _weekOfYear(DateTime date) {
    final firstDayOfYear = DateTime(date.year, 1, 1);
    final daysOffset = firstDayOfYear.weekday - DateTime.monday;
    final firstMonday = firstDayOfYear.subtract(Duration(days: daysOffset));
    return ((date.difference(firstMonday).inDays) / 7).floor() + 1;
  }

  double _hoursBetween(TimeOfDay? start, TimeOfDay? end) {
    if (start == null || end == null) return 0;
    final startMinutes = start.hour * 60 + start.minute;
    final endMinutes = end.hour * 60 + end.minute;
    final diff = endMinutes - startMinutes;
    return diff > 0 ? diff / 60.0 : 0;
  }

  void _confirmBooking() {
    if (!_formKey.currentState!.validate()) return;
    if (_paymentMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a payment method')));
      return;
    }

    // Basic validations
    if (_selectedDates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select at least one date')));
      return;
    }
    if ((_serviceType == ServiceType.perHour || _serviceType == ServiceType.perShift) && (_startTime == null || _endTime == null)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select start and end time')));
      return;
    }

    final total = _calculateTotal();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Booking Confirmed'),
        content: Text('You booked ${widget.professionalName} for a total of \$${total.toStringAsFixed(2)}.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hire Caregiver')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Hiring ${widget.professionalName}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),

              // Date and time selection
              const Text('Dates', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ..._selectedDates.map((d) => Chip(
                        label: Text(d.toLocal().toString().split(' ').first),
                        onDeleted: () => setState(() => _selectedDates.removeWhere((x) => _isSameDay(x, d))),
                      )),
                  OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.date_range),
                    label: const Text('Add Date'),
                  ),
                ],
              ),

              const SizedBox(height: 12),
              const Text('Time Range (for hourly/shift)', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickStartTime,
                      icon: const Icon(Icons.schedule),
                      label: Text(_startTime == null ? 'Start Time' : _startTime!.format(context)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickEndTime,
                      icon: const Icon(Icons.schedule),
                      label: Text(_endTime == null ? 'End Time' : _endTime!.format(context)),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),
              const Text('Type of Service', style: TextStyle(fontWeight: FontWeight.w600)),
              Column(
                children: [
                  RadioListTile<ServiceType>(
                    value: ServiceType.perHour,
                    groupValue: _serviceType,
                    onChanged: (v) => setState(() => _serviceType = v!),
                    title: const Text('Per hour'),
                  ),
                  RadioListTile<ServiceType>(
                    value: ServiceType.perShift,
                    groupValue: _serviceType,
                    onChanged: (v) => setState(() => _serviceType = v!),
                    title: const Text('Per shift'),
                  ),
                  RadioListTile<ServiceType>(
                    value: ServiceType.perDay,
                    groupValue: _serviceType,
                    onChanged: (v) => setState(() => _serviceType = v!),
                    title: const Text('Per day'),
                  ),
                  RadioListTile<ServiceType>(
                    value: ServiceType.perWeek,
                    groupValue: _serviceType,
                    onChanged: (v) => setState(() => _serviceType = v!),
                    title: const Text('Per week'),
                  ),
                ],
              ),

              const SizedBox(height: 16),
              const Text('Payment Method', style: TextStyle(fontWeight: FontWeight.w600)),
              Column(
                children: [
                  RadioListTile<PaymentMethod>(
                    value: PaymentMethod.card,
                    groupValue: _paymentMethod,
                    onChanged: (v) => setState(() => _paymentMethod = v),
                    title: const Text('Credit / Debit Card'),
                  ),
                  RadioListTile<PaymentMethod>(
                    value: PaymentMethod.pix,
                    groupValue: _paymentMethod,
                    onChanged: (v) => setState(() => _paymentMethod = v),
                    title: const Text('PIX'),
                  ),
                  RadioListTile<PaymentMethod>(
                    value: PaymentMethod.bankTransfer,
                    groupValue: _paymentMethod,
                    onChanged: (v) => setState(() => _paymentMethod = v),
                    title: const Text('Bank Transfer'),
                  ),
                ],
              ),

              const SizedBox(height: 16),
              const Text('Summary', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              _SummaryView(
                serviceType: _serviceType,
                startTime: _startTime,
                endTime: _endTime,
                selectedDates: _selectedDates,
                pricePerHour: widget.pricePerHour,
                pricePerDay: widget.pricePerDay,
                pricePerWeek: widget.pricePerWeek,
                total: _calculateTotal(),
              ),

              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _confirmBooking,
                  child: const Text('Confirm Booking'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryView extends StatelessWidget {
  final ServiceType serviceType;
  final TimeOfDay? startTime;
  final TimeOfDay? endTime;
  final List<DateTime> selectedDates;
  final double pricePerHour;
  final double pricePerDay;
  final double pricePerWeek;
  final double total;

  const _SummaryView({
    Key? key,
    required this.serviceType,
    required this.startTime,
    required this.endTime,
    required this.selectedDates,
    required this.pricePerHour,
    required this.pricePerDay,
    required this.pricePerWeek,
    required this.total,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    String line;
    switch (serviceType) {
      case ServiceType.perHour:
        final hours = _formatHours(startTime, endTime);
        final days = selectedDates.isEmpty ? 1 : selectedDates.length;
        line = 'Service: $hours x \$${pricePerHour.toStringAsFixed(0)} / hr x $days day(s)';
        break;
      case ServiceType.perShift:
        line = 'Service: 8 hours x \$${pricePerHour.toStringAsFixed(0)} / hr x ${selectedDates.isEmpty ? 1 : selectedDates.length} shift(s)';
        break;
      case ServiceType.perDay:
        line = 'Service: ${selectedDates.isEmpty ? 1 : selectedDates.length} day(s) x \$${pricePerDay.toStringAsFixed(0)} / day';
        break;
      case ServiceType.perWeek:
        line = 'Service: ${selectedDates.isEmpty ? 1 : _uniqueWeekCount(selectedDates)} week(s) x \$${pricePerWeek.toStringAsFixed(0)} / week';
        break;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(line),
            const SizedBox(height: 6),
            Text('Total: \$${total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  String _formatHours(TimeOfDay? start, TimeOfDay? end) {
    if (start == null || end == null) return '0 hours';
    final startMinutes = start.hour * 60 + start.minute;
    final endMinutes = end.hour * 60 + end.minute;
    final diff = endMinutes - startMinutes;
    final hours = diff > 0 ? (diff / 60.0) : 0;
    return '${hours.toStringAsFixed(1)} hours';
  }

  int _uniqueWeekCount(List<DateTime> dates) {
    final keys = dates.map((d) => '${d.year}-${_weekOfYear(d)}').toSet();
    return keys.isEmpty ? 1 : keys.length;
  }

  int _weekOfYear(DateTime date) {
    final firstDayOfYear = DateTime(date.year, 1, 1);
    final daysOffset = firstDayOfYear.weekday - DateTime.monday;
    final firstMonday = firstDayOfYear.subtract(Duration(days: daysOffset));
    return ((date.difference(firstMonday).inDays) / 7).floor() + 1;
  }
}


