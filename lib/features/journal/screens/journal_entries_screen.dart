import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/providers/theme_provider.dart';
import '../../../core/security/encryption_service.dart';
import '../../../core/services/review_service.dart';
import '../../premium/providers/premium_provider.dart';
import '../../premium/screens/premium_screen.dart';
import '../data/journal_repository.dart';
import '../models/journal_entry.dart';

class JournalEntriesScreen extends StatefulWidget {
  final EncryptionService encryptionService;
  const JournalEntriesScreen({super.key, required this.encryptionService});

  @override
  State<JournalEntriesScreen> createState() => _JournalEntriesScreenState();
}

class _JournalEntriesScreenState extends State<JournalEntriesScreen> {
  final _repo = JournalRepository();
  List<JournalEntry>? _entries;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final entries = await _repo.getAllEntries();
    if (mounted) setState(() => _entries = entries);
  }

  String _preview(JournalEntry entry) {
    try {
      final dec =
          widget.encryptionService.decrypt(entry.encryptedContent, entry.iv);
      return dec.length > 60 ? '${dec.substring(0, 60)}…' : dec;
    } catch (_) {
      return '[Encrypted]';
    }
  }

  Future<void> _confirmDelete(JournalEntry entry) async {
    final tp = context.read<ThemeProvider>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: tp.surface,
        title: Text('Delete Entry?', style: TextStyle(color: tp.textPrimary)),
        content: Text(
            'This entry is permanently deleted and cannot be recovered.',
            style: TextStyle(color: tp.textSecondary, fontSize: 15)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel', style: TextStyle(color: tp.textSecondary)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Delete', style: TextStyle(color: tp.primary)),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _repo.deleteEntry(entry.id);
      _load();
    }
  }

  Future<void> _openEditor() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _EditorScreen(
          encryptionService: widget.encryptionService,
          repo: _repo,
        ),
      ),
    );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();

    return Scaffold(
      backgroundColor: tp.background,
      appBar: AppBar(
        title: const Text('My Journal'),
        actions: [
          IconButton(
            icon: Icon(Icons.lock_outline, color: tp.textSecondary),
            tooltip: 'Lock journal',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      floatingActionButton: Builder(builder: (ctx) {
        final isPro = ctx.watch<PremiumProvider>().isPro;
        final count = _entries?.length ?? 0;
        final atLimit = !isPro && count >= 5;
        return FloatingActionButton.extended(
          onPressed: atLimit
              ? () => Navigator.push(ctx,
                    MaterialPageRoute(builder: (_) => const PremiumScreen()))
              : _openEditor,
          backgroundColor: atLimit ? const Color(0xFFFFB300) : tp.secondary,
          icon: Icon(atLimit ? Icons.lock : Icons.edit, color: Colors.white),
          label: Text(
            atLimit ? 'Pro\'ya Geç (5 limit)' : 'New Entry',
            style: const TextStyle(color: Colors.white),
          ),
        );
      }),
      body: _entries == null
          ? Center(child: CircularProgressIndicator(color: tp.secondary))
          : _entries!.isEmpty
              ? _empty(tp)
              : _list(tp),
    );
  }

  Widget _empty(ThemeProvider tp) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.book_outlined, color: tp.border, size: 72),
            const SizedBox(height: 20),
            Text('No entries yet',
                style: TextStyle(color: tp.textSecondary, fontSize: 20)),
            const SizedBox(height: 8),
            Text('Tap the button below to write your first encrypted entry.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: tp.textSecondary.withValues(alpha: 0.6),
                    fontSize: 15)),
          ]),
        ),
      );

  Widget _list(ThemeProvider tp) => ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        itemCount: _entries!.length,
        itemBuilder: (_, i) {
          final entry = _entries![i];
          return Dismissible(
            key: Key('entry_${entry.id}'),
            direction: DismissDirection.endToStart,
            confirmDismiss: (_) async {
              await _confirmDelete(entry);
              return false;
            },
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              decoration: BoxDecoration(
                color: const Color(0xFF2D0000),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(Icons.delete, color: tp.primary, size: 28),
            ),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: tp.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: tp.border),
              ),
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                onTap: () => _showDetail(entry, tp),
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: tp.secondary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.lock, color: tp.secondary, size: 20),
                ),
                title: Text(_preview(entry),
                    style: TextStyle(
                        color: tp.textPrimary, fontSize: 15, height: 1.4)),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: Text(_fmt(entry.createdAt),
                      style: TextStyle(color: tp.textSecondary, fontSize: 13)),
                ),
                trailing: Icon(Icons.chevron_right, color: tp.textSecondary),
              ),
            ),
          );
        },
      );

  void _showDetail(JournalEntry entry, ThemeProvider tp) {
    String content;
    try {
      content =
          widget.encryptionService.decrypt(entry.encryptedContent, entry.iv);
    } catch (_) {
      content = '[Could not decrypt entry]';
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: tp.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        minChildSize: 0.4,
        expand: false,
        builder: (_, ctrl) => ListView(
          controller: ctrl,
          padding: const EdgeInsets.all(24),
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(_fmt(entry.createdAt),
                  style: TextStyle(color: tp.textSecondary, fontSize: 14)),
              IconButton(
                icon: Icon(Icons.close, color: tp.textSecondary),
                onPressed: () => Navigator.pop(context),
              ),
            ]),
            const SizedBox(height: 16),
            Text(content,
                style: TextStyle(
                    color: tp.textPrimary, fontSize: 18, height: 1.7)),
          ],
        ),
      ),
    );
  }

  String _fmt(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}  $h:$m';
  }
}

class _EditorScreen extends StatefulWidget {
  final EncryptionService encryptionService;
  final JournalRepository repo;
  const _EditorScreen({required this.encryptionService, required this.repo});

  @override
  State<_EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<_EditorScreen> {
  final _ctrl = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) {
      setState(() => _error = 'Write something before saving.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final encrypted = widget.encryptionService.encrypt(text);
      final parts = encrypted.split(':');
      if (parts.length != 2) throw StateError('Encryption format error');
      final entry = JournalEntry()
        ..encryptedContent = parts[0]
        ..iv = parts[1]
        ..createdAt = DateTime.now();
      await widget.repo.saveEntry(entry);
      await ReviewService.recordPositiveAction();
      unawaited(ReviewService.maybeRequestReview());
      if (mounted) Navigator.pop(context);
    } catch (_) {
      setState(() {
        _saving = false;
        _error = 'Failed to save entry.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();
    return Scaffold(
      backgroundColor: tp.background,
      appBar: AppBar(
        title: const Text('New Entry'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Color(0xFF1E88E5)))
                  : const Text('Save',
                      style: TextStyle(
                          color: Color(0xFF1E88E5),
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          if (_error != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                  color: const Color(0xFF2D0000),
                  borderRadius: BorderRadius.circular(10)),
              child: Text(_error!,
                  style: const TextStyle(color: Color(0xFFFF6B6B))),
            ),
            const SizedBox(height: 12),
          ],
          Expanded(
            child: TextField(
              controller: _ctrl,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              autofocus: true,
              style:
                  TextStyle(color: tp.textPrimary, fontSize: 18, height: 1.7),
              decoration: InputDecoration(
                hintText: 'Write your thoughts here...',
                hintStyle: TextStyle(
                    color: tp.textSecondary.withValues(alpha: 0.5),
                    fontSize: 18),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(8),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
