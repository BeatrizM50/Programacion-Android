import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../models.dart';
import 'seed.dart';
import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [Clients, Vehicles, Mechanics, Parts, Orders, OrderItems, Payments],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor, DateTime? seedNow])
      : _seedNow = seedNow,
        super(executor ?? driftDatabase(name: 'el_piston'));

  final DateTime? _seedNow;

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await seedDatabase(this, now: _seedNow ?? DateTime.now());
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
