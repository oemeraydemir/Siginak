import 'package:isar/isar.dart';

import '../models/journal_entry.dart';

class JournalRepository {
  Isar get _isar => Isar.getInstance()!;

  Future<List<JournalEntry>> getAllEntries() async {
    return _isar.journalEntrys.where().sortByCreatedAtDesc().findAll();
  }

  Future<void> saveEntry(JournalEntry entry) async {
    await _isar.writeTxn(() async {
      await _isar.journalEntrys.put(entry);
    });
  }

  Future<void> deleteEntry(Id id) async {
    await _isar.writeTxn(() async {
      await _isar.journalEntrys.delete(id);
    });
  }
}
