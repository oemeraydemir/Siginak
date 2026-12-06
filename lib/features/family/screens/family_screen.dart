import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/providers/locale_provider.dart';
import '../../../core/providers/theme_provider.dart';
import '../../../core/services/review_service.dart';
import '../../premium/providers/premium_provider.dart';
import '../../premium/screens/premium_screen.dart';
import '../models/family_models.dart';

class FamilyScreen extends StatefulWidget {
  const FamilyScreen({super.key});

  @override
  State<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends State<FamilyScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  List<FamilyMember> _members = [];
  List<MeetingPoint> _points = [];
  EmergencyPlan _plan = const EmergencyPlan(
      meetingMessage: '',
      outOfCityContact: '',
      outOfCityPhone: '',
      customRules: []);
  bool _loaded = false;

  static const _prefMembers = 'family_members';
  static const _prefPoints = 'family_meeting_points';
  static const _prefPlan = 'family_plan';

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  // Kan grubu ve tıbbi notlar gibi hassas veriler Android Keystore / iOS
  // Keychain destekli güvenli depolamada tutulur. Eski sürümlerde bu veriler
  // düz SharedPreferences'taydı; ilk açılışta buraya taşınır ve silinir.
  static const _secure = FlutterSecureStorage();

  Future<List<String>> _readList(SharedPreferences prefs, String key) async {
    try {
      final raw = await _secure.read(key: key);
      if (raw != null) return (jsonDecode(raw) as List<dynamic>).cast<String>();
    } catch (_) {}
    final legacy = prefs.getStringList(key);
    if (legacy != null) {
      await _writeList(key, legacy);
      await prefs.remove(key);
      return legacy;
    }
    return [];
  }

  Future<void> _writeList(String key, List<String> value) =>
      _secure.write(key: key, value: jsonEncode(value));

  Future<String?> _readPlan(SharedPreferences prefs) async {
    try {
      final raw = await _secure.read(key: _prefPlan);
      if (raw != null) return raw;
    } catch (_) {}
    final legacy = prefs.getString(_prefPlan);
    if (legacy != null) {
      await _secure.write(key: _prefPlan, value: legacy);
      await prefs.remove(_prefPlan);
    }
    return legacy;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final membersJson = await _readList(prefs, _prefMembers);
    final pointsJson = await _readList(prefs, _prefPoints);
    final planJson = await _readPlan(prefs);
    if (!mounted) return;
    setState(() {
      try {
        _members = membersJson
            .map((s) => FamilyMember.fromJson(jsonDecode(s)))
            .toList();
        _points =
            pointsJson.map((s) => MeetingPoint.fromJson(jsonDecode(s))).toList();
        if (planJson != null) {
          _plan = EmergencyPlan.fromJson(jsonDecode(planJson));
        }
      } catch (_) {
        // Bozuk kayıt uygulamayı çökertmesin; boş listelerle devam et.
      }
      _loaded = true;
    });
  }

  Future<void> _saveMembers() =>
      _writeList(_prefMembers, _members.map((m) => jsonEncode(m.toJson())).toList());

  Future<void> _savePoints() =>
      _writeList(_prefPoints, _points.map((p) => jsonEncode(p.toJson())).toList());

  Future<void> _savePlan() =>
      _secure.write(key: _prefPlan, value: jsonEncode(_plan.toJson()));

  @override
  Widget build(BuildContext context) {
    final tp = context.watch<ThemeProvider>();
    final lang = context.watch<LocaleProvider>().locale.languageCode;
    String t(String tr, String en, String de) => lang == 'tr'
        ? tr
        : lang == 'de'
            ? de
            : en;

    return Scaffold(
      backgroundColor: tp.background,
      appBar: AppBar(
        title: Text(t('Aile Planı', 'Family Plan', 'Familienplan')),
        bottom: TabBar(
          controller: _tabs,
          labelColor: tp.primary,
          unselectedLabelColor: tp.textSecondary,
          indicatorColor: tp.primary,
          tabs: [
            Tab(
                text:
                    t('👨‍👩‍👧 Aile', '👨‍👩‍👧 Members', '👨‍👩‍👧 Familie')),
            Tab(text: t('📍 Buluşma', '📍 Meeting', '📍 Treffpunkt')),
            Tab(text: t('📋 Plan', '📋 Plan', '📋 Plan')),
          ],
        ),
      ),
      body: !_loaded
          ? Center(child: CircularProgressIndicator(color: tp.primary))
          : TabBarView(
              controller: _tabs,
              children: [
                _buildMembersTab(tp, lang, t),
                _buildMeetingTab(tp, lang, t),
                _buildPlanTab(tp, lang, t),
              ],
            ),
    );
  }

  // ── TAB 1: Family Members ─────────────────────────────────────────────────

  Widget _buildMembersTab(ThemeProvider tp, String lang, Function t) {
    return Scaffold(
      backgroundColor: tp.background,
      floatingActionButton: Builder(builder: (ctx) {
        final isPro = ctx.watch<PremiumProvider>().isPro;
        final atLimit = !isPro && _members.length >= 3;
        return FloatingActionButton.extended(
          onPressed: atLimit
              ? () => Navigator.push(ctx,
                    MaterialPageRoute(builder: (_) => const PremiumScreen()))
              : () => _showMemberDialog(context, tp, lang, t),
          backgroundColor: atLimit ? const Color(0xFFFFB300) : tp.primary,
          icon: Icon(atLimit ? Icons.lock : Icons.person_add,
              color: Colors.white),
          label: Text(
            atLimit
                ? t('Pro\'ya Geç (3 limit)',
                    'Upgrade to Pro (3 max)',
                    'Pro kaufen (3 max)')
                : t('Ekle', 'Add', 'Hinzufügen'),
            style: const TextStyle(color: Colors.white),
          ),
        );
      }),
      body: _members.isEmpty
          ? _emptyState(
              tp,
              Icons.people_outline,
              t('Henüz aile üyesi eklenmedi', 'No family members added yet',
                  'Noch keine Familienmitglieder'),
              t('+ Ekle butonuna bas', 'Tap + Add button',
                  '+ Hinzufügen tippen'))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF001A2D),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: const Color(0xFF1E88E5).withValues(alpha: 0.3)),
                  ),
                  child: Row(children: [
                    const Icon(Icons.offline_bolt,
                        color: Color(0xFF1E88E5), size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(
                            t(
                                'Tüm bilgiler cihazda yerel olarak saklanır. İnternet gerekmez.',
                                'All data stored locally. No internet required.',
                                'Alle Daten lokal gespeichert. Kein Internet.'),
                            style: TextStyle(
                                color: tp.textSecondary, fontSize: 12))),
                  ]),
                ),
                ..._members.map((m) => _MemberCard(
                      tp: tp,
                      member: m,
                      onEdit: () =>
                          _showMemberDialog(context, tp, lang, t, existing: m),
                      onDelete: () => setState(() {
                        _members.removeWhere((x) => x.id == m.id);
                        _saveMembers();
                      }),
                      onCall: () {
                        Clipboard.setData(ClipboardData(text: m.phone));
                        HapticFeedback.lightImpact();
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(
                                '${m.phone} ${t("kopyalandı", "copied", "kopiert")}'),
                            backgroundColor: const Color(0xFF333333),
                            duration: const Duration(seconds: 2)));
                      },
                    )),
              ],
            ),
    );
  }

  // ── TAB 2: Meeting Points ─────────────────────────────────────────────────

  Widget _buildMeetingTab(ThemeProvider tp, String lang, Function t) {
    return Scaffold(
      backgroundColor: tp.background,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showPointDialog(context, tp, lang, t),
        backgroundColor: const Color(0xFFFF7043),
        icon: const Icon(Icons.add_location, color: Colors.white),
        label: Text(t('Nokta Ekle', 'Add Point', 'Punkt hinzufügen'),
            style: const TextStyle(color: Colors.white)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          // Instructions
          Container(
            padding: const EdgeInsets.all(14),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1200),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: const Color(0xFFFFB300).withValues(alpha: 0.4)),
            ),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.info, color: Color(0xFFFFB300), size: 18),
                const SizedBox(width: 8),
                Text(t('Buluşma Noktaları', 'Meeting Points', 'Treffpunkte'),
                    style: const TextStyle(
                        color: Color(0xFFFFB300),
                        fontWeight: FontWeight.bold,
                        fontSize: 14)),
              ]),
              const SizedBox(height: 8),
              Text(
                  t(
                      'İnternet olmadığında aile üyelerinizin nerede buluşacağını önceden belirleyin. Birincil ve yedek noktalar ekleyin.',
                      'Pre-determine where family members will meet when there is no internet. Add primary and backup points.',
                      'Legen Sie im Voraus fest, wo Familienmitglieder sich treffen, wenn kein Internet verfügbar ist.'),
                  style: TextStyle(
                      color: tp.textSecondary, fontSize: 13, height: 1.4)),
            ]),
          ),
          if (_points.isEmpty)
            _emptyState(
                tp,
                Icons.location_off,
                t('Buluşma noktası yok', 'No meeting points',
                    'Keine Treffpunkte'),
                t('Aşağıdaki butona bas', 'Tap button below',
                    'Schaltfläche unten'))
          else
            ..._points.map((p) => _PointCard(
                  tp: tp,
                  point: p,
                  onEdit: () =>
                      _showPointDialog(context, tp, lang, t, existing: p),
                  onDelete: () => setState(() {
                    _points.removeWhere((x) => x.id == p.id);
                    _savePoints();
                  }),
                )),
        ],
      ),
    );
  }

  // ── TAB 3: Emergency Plan ─────────────────────────────────────────────────

  Widget _buildPlanTab(ThemeProvider tp, String lang, Function t) {
    final msgCtrl = TextEditingController(text: _plan.meetingMessage);
    final contactCtrl = TextEditingController(text: _plan.outOfCityContact);
    final phoneCtrl = TextEditingController(text: _plan.outOfCityPhone);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SectionHeader(
            tp: tp,
            title: t('🆘 Acil Buluşma Mesajı', '🆘 Emergency Meeting Message',
                '🆘 Notfall-Treffnachricht')),
        _PlanCard(
          tp: tp,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
                t(
                    'Bu mesaj internet olmadığında SMS olarak gönderilebilir:',
                    'This message can be sent as SMS when there is no internet:',
                    'Diese Nachricht kann als SMS ohne Internet gesendet werden:'),
                style: TextStyle(color: tp.textSecondary, fontSize: 13)),
            const SizedBox(height: 10),
            TextField(
              controller: msgCtrl,
              maxLines: 3,
              style: TextStyle(color: tp.textPrimary, fontSize: 15),
              decoration: InputDecoration(
                hintText: t(
                    'Örn: Deprem oldu, 1. noktada buluşuyoruz. Güvende miyim.',
                    'E.g.: Earthquake happened, meeting at point 1. I am safe.',
                    'z.B.: Erdbeben, treffen uns an Punkt 1. Ich bin sicher.'),
                hintStyle: TextStyle(
                    color: tp.textSecondary.withValues(alpha: 0.5),
                    fontSize: 13),
                filled: true,
                fillColor: tp.background,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none),
              ),
              onChanged: (v) {
                _plan = EmergencyPlan(
                    meetingMessage: v,
                    outOfCityContact: _plan.outOfCityContact,
                    outOfCityPhone: _plan.outOfCityPhone,
                    customRules: _plan.customRules);
                _savePlan();
              },
            ),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(
                  child: ElevatedButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: msgCtrl.text));
                  HapticFeedback.lightImpact();
                },
                icon: const Icon(Icons.copy, size: 16),
                label: Text(t('Kopyala', 'Copy', 'Kopieren')),
                style: ElevatedButton.styleFrom(
                    backgroundColor: tp.surface,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8))),
              )),
            ]),
          ]),
        ),
        const SizedBox(height: 14),
        _SectionHeader(
            tp: tp,
            title: t('📞 Şehir Dışı İletişim', '📞 Out-of-City Contact',
                '📞 Außerstädtischer Kontakt')),
        _PlanCard(
          tp: tp,
          child: Column(children: [
            TextField(
              controller: contactCtrl,
              style: TextStyle(color: tp.textPrimary, fontSize: 15),
              decoration: InputDecoration(
                labelText: t('Kişi adı', 'Contact name', 'Kontaktname'),
                labelStyle: TextStyle(color: tp.textSecondary),
                filled: true,
                fillColor: tp.background,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none),
              ),
              onChanged: (v) {
                _plan = EmergencyPlan(
                    meetingMessage: _plan.meetingMessage,
                    outOfCityContact: v,
                    outOfCityPhone: _plan.outOfCityPhone,
                    customRules: _plan.customRules);
                _savePlan();
              },
            ),
            const SizedBox(height: 10),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              style: TextStyle(color: tp.textPrimary, fontSize: 15),
              decoration: InputDecoration(
                labelText: t('Telefon', 'Phone', 'Telefon'),
                labelStyle: TextStyle(color: tp.textSecondary),
                filled: true,
                fillColor: tp.background,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none),
              ),
              onChanged: (v) {
                _plan = EmergencyPlan(
                    meetingMessage: _plan.meetingMessage,
                    outOfCityContact: _plan.outOfCityContact,
                    outOfCityPhone: v,
                    customRules: _plan.customRules);
                _savePlan();
              },
            ),
            const SizedBox(height: 8),
            Text(
                t(
                    '💡 Aile üyelerinin birbirleriyle bağlantı kuramadığında arayacakları şehir dışındaki kişi.',
                    '💡 Person outside the city that family members call when they cannot reach each other.',
                    '💡 Person außerhalb der Stadt, die Familienmitglieder anrufen wenn sie sich nicht erreichen können.'),
                style: TextStyle(
                    color: tp.textSecondary, fontSize: 12, height: 1.4)),
          ]),
        ),
        const SizedBox(height: 14),
        _SectionHeader(
            tp: tp,
            title: t('📋 Aile Afet Kuralları', '📋 Family Disaster Rules',
                '📋 Familiennotfallregeln')),
        _PlanCard(
          tp: tp,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ..._defaultRules(lang).map((rule) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.check_circle,
                            color: Color(0xFF43A047), size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                            child: Text(rule,
                                style: TextStyle(
                                    color: tp.textPrimary,
                                    fontSize: 13,
                                    height: 1.4))),
                      ]),
                )),
            const SizedBox(height: 4),
            Text(
                t(
                    '⚡ Bu kuralları tüm aile üyelerinizle paylaşın ve ezberletin.',
                    '⚡ Share these rules with all family members and have them memorize.',
                    '⚡ Diese Regeln mit allen Familienmitgliedern teilen und auswendig lernen.'),
                style: const TextStyle(
                    color: Color(0xFFFFB300), fontSize: 12, height: 1.4)),
          ]),
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  List<String> _defaultRules(String lang) {
    if (lang == 'tr')
      return [
        'Deprem veya afet anında hemen dışarı çık — asansör kullanma.',
        'Önceden belirlenen 1. buluşma noktasına git.',
        '1. nokta erişilemezse, 2. yedek noktaya git.',
        'Şehir dışı irtibat kişisini ara ve durumu bildir.',
        'Aile gruplarına SMS at — kısa ve net: "Güvendeyim, [nokta]dadayım."',
        'Telefonunu koruma altına al — sadece acil durumlarda kullan.',
        'Okul/iş arkadaşları: her kişinin acil konuşma kişisi önceden belirlensin.',
      ];
    if (lang == 'de')
      return [
        'Bei Erdbeben oder Katastrophe sofort ins Freie — kein Aufzug.',
        'Zum vorher festgelegten Treffpunkt 1 gehen.',
        'Wenn Punkt 1 nicht erreichbar, zu Backup-Punkt 2 gehen.',
        'Außerstädtischen Kontakt anrufen und Lage melden.',
        'SMS an Familiengruppen — kurz und klar: "Ich bin sicher, bei [Punkt]."',
        'Handy schonen — nur für Notfälle verwenden.',
        'Schule/Arbeit: Jede Person hat im Voraus einen Notfallkontakt.',
      ];
    return [
      'During earthquake or disaster, exit building immediately — no elevator.',
      'Go to predetermined meeting point 1.',
      'If point 1 unreachable, go to backup point 2.',
      'Call out-of-city contact and report situation.',
      'SMS family group — short and clear: "I am safe, at [point]."',
      'Conserve phone battery — use only for emergencies.',
      'School/work: Each person has a pre-designated emergency contact.',
    ];
  }

  Widget _emptyState(
          ThemeProvider tp, IconData icon, String title, String sub) =>
      Padding(
        padding: const EdgeInsets.only(top: 60),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: tp.border, size: 64),
          const SizedBox(height: 16),
          Text(title, style: TextStyle(color: tp.textSecondary, fontSize: 18)),
          const SizedBox(height: 6),
          Text(sub,
              style: TextStyle(
                  color: tp.textSecondary.withValues(alpha: 0.6),
                  fontSize: 14)),
        ]),
      );

  // Dialogs
  void _showMemberDialog(
      BuildContext ctx, ThemeProvider tp, String lang, Function t,
      {FamilyMember? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final relCtrl = TextEditingController(text: existing?.relation ?? '');
    final phone1Ctrl = TextEditingController(text: existing?.phone ?? '');
    final phone2Ctrl = TextEditingController(text: existing?.phone2 ?? '');
    final bloodCtrl = TextEditingController(text: existing?.bloodType ?? '');
    final medCtrl = TextEditingController(text: existing?.medicalNotes ?? '');
    String emoji = existing?.photo ?? '👤';

    final emojis = [
      '👤',
      '👨',
      '👩',
      '👦',
      '👧',
      '👴',
      '👵',
      '👶',
      '🧑',
      '👩‍⚕️',
      '👨‍⚕️'
    ];

    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: tp.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (bCtx) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, 20 + MediaQuery.of(bCtx).viewInsets.bottom),
        child: StatefulBuilder(
            builder: (_, setLocal) =>
                Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(
                      existing == null
                          ? t('Üye Ekle', 'Add Member', 'Mitglied hinzufügen')
                          : t('Düzenle', 'Edit', 'Bearbeiten'),
                      style: TextStyle(
                          color: tp.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  // Emoji picker
                  Wrap(
                      spacing: 8,
                      children: emojis
                          .map((e) => GestureDetector(
                                onTap: () => setLocal(() => emoji = e),
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        color: emoji == e
                                            ? tp.primary
                                            : Colors.transparent,
                                        width: 2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(e,
                                      style: const TextStyle(fontSize: 24)),
                                ),
                              ))
                          .toList()),
                  const SizedBox(height: 12),
                  _field(tp, nameCtrl,
                      t('Ad Soyad', 'Full Name', 'Vollständiger Name')),
                  const SizedBox(height: 8),
                  _field(
                      tp,
                      relCtrl,
                      t(
                          'Yakınlık (Anne, Baba...)',
                          'Relation (Mother, Father...)',
                          'Beziehung (Mutter, Vater...)')),
                  const SizedBox(height: 8),
                  _field(tp, phone1Ctrl, t('Telefon 1', 'Phone 1', 'Telefon 1'),
                      keyboard: TextInputType.phone),
                  const SizedBox(height: 8),
                  _field(
                      tp,
                      phone2Ctrl,
                      t('Telefon 2 (iş/okul)', 'Phone 2 (work/school)',
                          'Telefon 2 (Arbeit/Schule)'),
                      keyboard: TextInputType.phone),
                  const SizedBox(height: 8),
                  _field(
                      tp,
                      bloodCtrl,
                      t('Kan Grubu (A+, 0-)', 'Blood Type (A+, 0-)',
                          'Blutgruppe (A+, 0-)')),
                  const SizedBox(height: 8),
                  _field(
                      tp,
                      medCtrl,
                      t(
                          'Tıbbi Not (ilaç, alerji)',
                          'Medical notes (medication, allergy)',
                          'Medizinische Notizen')),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: () {
                      if (nameCtrl.text.trim().isEmpty) return;
                      final member = FamilyMember(
                        id: existing?.id ??
                            DateTime.now().millisecondsSinceEpoch.toString(),
                        name: nameCtrl.text.trim(),
                        relation: relCtrl.text.trim(),
                        phone: phone1Ctrl.text.trim(),
                        phone2: phone2Ctrl.text.trim(),
                        bloodType: bloodCtrl.text.trim(),
                        medicalNotes: medCtrl.text.trim(),
                        photo: emoji,
                      );
                      setState(() {
                        if (existing != null) {
                          final i =
                              _members.indexWhere((m) => m.id == existing.id);
                          if (i >= 0) _members[i] = member;
                        } else
                          _members.add(member);
                      });
                      _saveMembers();
                      ReviewService.recordPositiveAction();
                      ReviewService.maybeRequestReview();
                      Navigator.pop(bCtx);
                    },
                    style: ElevatedButton.styleFrom(
                        backgroundColor: tp.primary,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12))),
                    child: Text(t('Kaydet', 'Save', 'Speichern'),
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ])),
      ),
    );
  }

  void _showPointDialog(
      BuildContext ctx, ThemeProvider tp, String lang, Function t,
      {MeetingPoint? existing}) {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final addrCtrl = TextEditingController(text: existing?.address ?? '');
    bool isPrimary = existing?.isPrimary ?? _points.isEmpty;

    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: tp.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (bCtx) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 20, 20, 20 + MediaQuery.of(bCtx).viewInsets.bottom),
        child: StatefulBuilder(
            builder: (_, setLocal) =>
                Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(
                      existing == null
                          ? t('Buluşma Noktası Ekle', 'Add Meeting Point',
                              'Treffpunkt hinzufügen')
                          : t('Düzenle', 'Edit', 'Bearbeiten'),
                      style: TextStyle(
                          color: tp.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  _field(
                      tp,
                      nameCtrl,
                      t('Nokta adı (Ev önü, Park...)',
                          'Point name (Home entrance, Park...)', 'Punktname')),
                  const SizedBox(height: 8),
                  _field(
                      tp,
                      descCtrl,
                      t('Açıklama (Nasıl tanınır?)',
                          'Description (How to recognize?)', 'Beschreibung'),
                      maxLines: 2),
                  const SizedBox(height: 8),
                  _field(
                      tp,
                      addrCtrl,
                      t(
                          'Adres / Konum tarifi',
                          'Address / Location description',
                          'Adresse / Wegbeschreibung'),
                      maxLines: 2),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    value: isPrimary,
                    activeThumbColor: tp.primary,
                    onChanged: (v) => setLocal(() => isPrimary = v),
                    title: Text(
                        t('Birincil Buluşma Noktası', 'Primary Meeting Point',
                            'Primärer Treffpunkt'),
                        style: TextStyle(color: tp.textPrimary, fontSize: 14)),
                    subtitle: Text(
                        t(
                            'Kapalıysa yedek nokta kullanılır',
                            'If unavailable, use backup point',
                            'Falls nicht erreichbar, Backup-Punkt nutzen'),
                        style:
                            TextStyle(color: tp.textSecondary, fontSize: 12)),
                  ),
                  const SizedBox(height: 14),
                  ElevatedButton(
                    onPressed: () {
                      if (nameCtrl.text.trim().isEmpty) return;
                      final point = MeetingPoint(
                        id: existing?.id ??
                            DateTime.now().millisecondsSinceEpoch.toString(),
                        name: nameCtrl.text.trim(),
                        description: descCtrl.text.trim(),
                        address: addrCtrl.text.trim(),
                        isPrimary: isPrimary,
                      );
                      setState(() {
                        if (existing != null) {
                          final i =
                              _points.indexWhere((p) => p.id == existing.id);
                          if (i >= 0) _points[i] = point;
                        } else
                          _points.add(point);
                      });
                      _savePoints();
                      Navigator.pop(bCtx);
                    },
                    style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF7043),
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(48),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12))),
                    child: Text(t('Kaydet', 'Save', 'Speichern'),
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ])),
      ),
    );
  }

  Widget _field(ThemeProvider tp, TextEditingController ctrl, String label,
          {TextInputType? keyboard, int maxLines = 1}) =>
      TextField(
        controller: ctrl,
        keyboardType: keyboard,
        maxLines: maxLines,
        style: TextStyle(color: tp.textPrimary, fontSize: 15),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: tp.textSecondary),
          filled: true,
          fillColor: tp.background,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none),
        ),
      );
}

// ── Sub-Widgets ───────────────────────────────────────────────────────────────

class _MemberCard extends StatelessWidget {
  final ThemeProvider tp;
  final FamilyMember member;
  final VoidCallback onEdit, onDelete, onCall;

  const _MemberCard(
      {required this.tp,
      required this.member,
      required this.onEdit,
      required this.onDelete,
      required this.onCall});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tp.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tp.border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(member.photo, style: const TextStyle(fontSize: 36)),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(member.name,
                    style: TextStyle(
                        color: tp.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.bold)),
                Text(member.relation,
                    style: TextStyle(color: tp.textSecondary, fontSize: 13)),
                if (member.bloodType.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                        color: const Color(0xFFE53935).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6)),
                    child: Text('🩸 ${member.bloodType}',
                        style: const TextStyle(
                            color: Color(0xFFE53935),
                            fontSize: 12,
                            fontWeight: FontWeight.bold)),
                  ),
              ])),
          PopupMenuButton<String>(
            color: tp.surface,
            icon: Icon(Icons.more_vert, color: tp.textSecondary),
            onSelected: (v) {
              if (v == 'edit')
                onEdit();
              else if (v == 'delete') onDelete();
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                  value: 'edit',
                  child: Row(children: [
                    Icon(Icons.edit, color: tp.textSecondary, size: 18),
                    const SizedBox(width: 8),
                    Text('Edit', style: TextStyle(color: tp.textPrimary))
                  ])),
              PopupMenuItem(
                  value: 'delete',
                  child: const Row(children: [
                    Icon(Icons.delete, color: Color(0xFFE53935), size: 18),
                    SizedBox(width: 8),
                    Text('Delete', style: TextStyle(color: Color(0xFFE53935)))
                  ])),
            ],
          ),
        ]),
        if (member.phone.isNotEmpty) ...[
          const SizedBox(height: 10),
          const Divider(color: Color(0xFF2A2A2A)),
          const SizedBox(height: 6),
          GestureDetector(
            onTap: onCall,
            child: Row(children: [
              Icon(Icons.phone, color: const Color(0xFF43A047), size: 18),
              const SizedBox(width: 8),
              Text(member.phone,
                  style: const TextStyle(
                      color: Color(0xFF43A047),
                      fontSize: 15,
                      fontWeight: FontWeight.w600)),
              const Spacer(),
              Icon(Icons.copy, color: tp.textSecondary, size: 16),
            ]),
          ),
          if (member.phone2.isNotEmpty) ...[
            const SizedBox(height: 4),
            GestureDetector(
              onTap: () {
                Clipboard.setData(ClipboardData(text: member.phone2));
              },
              child: Row(children: [
                Icon(Icons.phone_forwarded, color: tp.textSecondary, size: 16),
                const SizedBox(width: 8),
                Text(member.phone2,
                    style: TextStyle(color: tp.textSecondary, fontSize: 13)),
              ]),
            ),
          ],
        ],
        if (member.medicalNotes.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
                color: const Color(0xFF1A1200),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                    color: const Color(0xFFFFB300).withValues(alpha: 0.3))),
            child: Row(children: [
              const Icon(Icons.medical_services,
                  color: Color(0xFFFFB300), size: 14),
              const SizedBox(width: 6),
              Expanded(
                  child: Text(member.medicalNotes,
                      style: const TextStyle(
                          color: Color(0xFFFFB300), fontSize: 12))),
            ]),
          ),
        ],
      ]),
    );
  }
}

class _PointCard extends StatelessWidget {
  final ThemeProvider tp;
  final MeetingPoint point;
  final VoidCallback onEdit, onDelete;

  const _PointCard(
      {required this.tp,
      required this.point,
      required this.onEdit,
      required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final color =
        point.isPrimary ? const Color(0xFF43A047) : const Color(0xFFFFB300);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tp.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8)),
            child: Text(point.isPrimary ? '1. PRIMARY' : '2. BACKUP',
                style: TextStyle(
                    color: color, fontSize: 11, fontWeight: FontWeight.bold)),
          ),
          const Spacer(),
          GestureDetector(
              onTap: onEdit,
              child: Icon(Icons.edit, color: tp.textSecondary, size: 20)),
          const SizedBox(width: 12),
          GestureDetector(
              onTap: onDelete,
              child: const Icon(Icons.delete_outline,
                  color: Color(0xFFE53935), size: 20)),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Icon(Icons.location_on, color: color, size: 22),
          const SizedBox(width: 8),
          Expanded(
              child: Text(point.name,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold))),
        ]),
        if (point.description.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(point.description,
              style: TextStyle(
                  color: tp.textSecondary, fontSize: 13, height: 1.4)),
        ],
        if (point.address.isNotEmpty) ...[
          const SizedBox(height: 8),
          Row(children: [
            Icon(Icons.map, color: tp.textSecondary, size: 14),
            const SizedBox(width: 6),
            Expanded(
                child: Text(point.address,
                    style: TextStyle(color: tp.textSecondary, fontSize: 13))),
            GestureDetector(
              onTap: () {
                Clipboard.setData(ClipboardData(text: point.address));
                HapticFeedback.lightImpact();
              },
              child: Icon(Icons.copy, color: tp.textSecondary, size: 16),
            ),
          ]),
        ],
      ]),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final ThemeProvider tp;
  final String title;
  const _SectionHeader({required this.tp, required this.title});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8, top: 4),
        child: Text(title,
            style: TextStyle(
                color: tp.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.bold)),
      );
}

class _PlanCard extends StatelessWidget {
  final ThemeProvider tp;
  final Widget child;
  const _PlanCard({required this.tp, required this.child});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: tp.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: tp.border)),
        child: child,
      );
}
