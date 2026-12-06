import 'package:isar/isar.dart';

part 'journal_entry.g.dart';

@collection
class JournalEntry {
  Id id = Isar.autoIncrement;

  late String encryptedContent;
  late String iv;
  late DateTime createdAt;
}
