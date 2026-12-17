// Histórico fictício das capturas (lib/core/db/demo_data.dart).
//
// Com EXPORT_DEMO_SEED=1 grava também docs/demo-seed/folego-demo.json, no
// formato do backup do app.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:folego/core/db/database.dart';
import 'package:folego/core/db/demo_data.dart';
import 'package:folego/features/settings/backup_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  test('gera ~8 semanas de histórico uma vez só', () async {
    sqfliteFfiInit();
    final db = await openWithFactory(databaseFactoryFfi, inMemoryDatabasePath);
    final monday = DateTime(2026, 11, 30, 12);
    await loadDemoData(db, monday);
    Future<int> count(String t) async =>
        (await db.rawQuery('SELECT COUNT(*) AS n FROM $t')).first['n'] as int;
    final sets = await count('serie');
    final cardio = await count('cardio');
    expect(sets, greaterThan(300));
    expect(cardio, inInclusiveRange(15, 40));
    expect(await count('avaliacao_corporal'), 6);
    expect(await count('meta_corporal'), 1);

    await loadDemoData(db, monday);
    expect(await count('serie'), sets);
    expect(await count('cardio'), cardio);

    if (Platform.environment['EXPORT_DEMO_SEED'] == '1') {
      final data = await BackupService(db).exportData();
      final f = File('docs/demo-seed/folego-demo.json');
      f.parent.createSync(recursive: true);
      f.writeAsStringSync(const JsonEncoder.withIndent(' ').convert(data));
    }
    await db.close();
  });
}
