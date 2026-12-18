import 'package:flutter/material.dart';
import 'package:medibook/contract/keys.dart';
import 'package:medibook/contract/service_scope.dart';
import 'package:medibook/models/appointment.dart';
import 'package:medibook/screens/appointments_screen.dart';
import 'package:medibook/utils/validators.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({
    super.key,
    required this.doctorId,
    required this.doctorName,
    required this.city,
  });

  final int doctorId;
  final String doctorName;
  final String city;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  String _two(int n) => n.toString().padLeft(2, '0');

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked == null) return;
    _dateController.text =
        '${picked.year}-${_two(picked.month)}-${_two(picked.day)}';
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked == null) return;
    _timeController.text = '${_two(picked.hour)}:${_two(picked.minute)}';
  }

  Future<void> _confirm() async {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      final services = ServiceScope.of(context);
      await services.store.insert(
        Appointment(
          doctorId: widget.doctorId,
          doctorName: widget.doctorName,
          patientName: _nameController.text.trim(),
          phone: _phoneController.text.trim(),
          date: _dateController.text,
          time: _timeController.text,
          userEmail: services.auth.currentEmail ?? '',
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking saved')),
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const AppointmentsScreen()),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book appointment')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                key: K.bookingDoctorCard,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFE0F2F1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.doctorName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.city,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF757575),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: K.patientName,
                controller: _nameController,
                validator: validatePatientName,
                decoration: const InputDecoration(
                  labelText: 'Patient name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: K.phone,
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                validator: validatePhone,
                decoration: const InputDecoration(
                  labelText: 'Phone',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: K.date,
                controller: _dateController,
                readOnly: true,
                onTap: _pickDate,
                validator: validateDate,
                decoration: const InputDecoration(
                  labelText: 'Date',
                  suffixIcon: Icon(Icons.calendar_today),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: K.time,
                controller: _timeController,
                readOnly: true,
                onTap: _pickTime,
                validator: validateTime,
                decoration: const InputDecoration(
                  labelText: 'Time',
                  suffixIcon: Icon(Icons.access_time),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                key: K.confirm,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: _saving ? null : _confirm,
                child: const Text('Confirm booking'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}