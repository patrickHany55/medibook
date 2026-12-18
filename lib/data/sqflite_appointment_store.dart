import 'package:path/path.dart' as p;
import 'package:medibook/contract/services.dart';
import 'package:medibook/models/appointment.dart';
import 'package:medibook/variant.dart';
import 'package:sqflite/sqflite.dart';

class SqfliteAppointmentStore implements AppointmentStore {
  SqfliteAppointmentStore({DatabaseFactory? factory, String? path})
    : _database = _openDatabase(factory ?? databaseFactory, path);

  final Future<Database> _database;

  static Future<Database> _openDatabase(
    DatabaseFactory factory,
    String? path,
  ) async {
    final databasePath =
        path ?? p.join(await getDatabasesPath(), 'medibook.db');

    return factory.openDatabase(
      databasePath,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (database, version) async {
          await database.execute('''
            CREATE TABLE appointments (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              doctorId INTEGER,
              doctorName TEXT,
              patientName TEXT,
              phone TEXT,
              date TEXT,
              time TEXT,
              userEmail TEXT
            )
          ''');
        },
      ),
    );
  }

  @override
  Future<int> insert(Appointment appointment) async {
    final database = await _database;
    final values = appointment.toMap()..remove('id');
    return database.insert('appointments', values);
  }

  @override
  Future<List<Appointment>> getAll() async {
    final database = await _database;
    final direction = sortNewestFirst ? 'DESC' : 'ASC';
    final rows = await database.query(
      'appointments',
      orderBy: 'date $direction, time $direction',
    );
    return rows.map(Appointment.fromMap).toList();
  }

  @override
  Future<void> delete(int id) async {
    final database = await _database;
    await database.delete('appointments', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> close() async {
    final database = await _database;
    await database.close();
  }
}
