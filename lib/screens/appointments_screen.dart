import 'package:flutter/material.dart';
import 'package:medibook/contract/keys.dart';
import 'package:medibook/contract/service_scope.dart';
import 'package:medibook/models/appointment.dart';
import 'package:medibook/variant.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({super.key});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  late Future<List<Appointment>> _appointments;

  @override
  void initState() {
    super.initState();
    _appointments = _load();
  }

  Future<List<Appointment>> _load() async {
    final items = await ServiceScope.of(context).store.getAll();
    return _sorted(items);
  }

  /// Sorts by date, then time. Newest first when sortNewestFirst is true.
  List<Appointment> _sorted(List<Appointment> items) {
    final list = [...items];
    list.sort((a, b) {
      final byDate = a.date.compareTo(b.date);
      final result = byDate != 0 ? byDate : a.time.compareTo(b.time);
      return sortNewestFirst ? -result : result;
    });
    return list;
  }

  void _reload() {
    setState(() {
      _appointments = _load();
    });
  }

  Future<void> _confirmAndDelete(Appointment appointment) async {
    final id = appointment.id;
    if (id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete booking?'),
        content: Text(
          'Delete the booking for ${appointment.patientName} with ${appointment.doctorName}?',
        ),
        actions: [
          TextButton(
            key: K.cancelDelete,
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: K.confirmDelete,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    await ServiceScope.of(context).store.delete(id);
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My appointments')),
      body: FutureBuilder<List<Appointment>>(
        future: _appointments,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return const Center(
              child: Text(
                'Could not load bookings.',
                style: TextStyle(color: Colors.red),
              ),
            );
          }

          final items = snapshot.data!;
          if (items.isEmpty) {
            return const Center(
              child: Text(
                'No bookings yet.',
                key: K.emptyAppointments,
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final appointment = items[index];
              return _AppointmentCard(
                appointment: appointment,
                onDelete: () => _confirmAndDelete(appointment),
              );
            },
          );
        },
      ),
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({required this.appointment, required this.onDelete});

  final Appointment appointment;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    const secondary = TextStyle(fontSize: 14, color: Color(0xFF757575));
    final id = appointment.id ?? 0;

    return Card(
      key: K.appointmentCard(id),
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
        title: Text(
          appointment.patientName,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(appointment.doctorName, style: secondary),
            Text('${appointment.date} ${appointment.time}', style: secondary),
          ],
        ),
        trailing: IconButton(
          key: K.appointmentDelete(id),
          icon: const Icon(Icons.delete, color: Colors.red),
          tooltip: 'Delete',
          onPressed: onDelete,
        ),
      ),
    );
  }
}