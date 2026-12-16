import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/services/tone_catalog.dart';
import '../../../core/utils/l10n_ext.dart';
import '../../../core/utils/prayer_calc.dart';
import '../../../data/models/alarm_category.dart';
import '../../alarms/screens/tone_picker_screen.dart';
import '../../prayer/data/prayer_cities.dart';
import '../../prayer/models/prayer.dart';
import '../../prayer/models/prayer_l10n.dart';
import '../../prayer/providers/prayer_providers.dart';
import '../../prayer/services/location_service.dart';

void _sheet(BuildContext context, Widget child) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => child,
    );

void showLocationSheet(BuildContext c) => _sheet(c, const _LocationSheet());
void showSettingsSheet(BuildContext c) => _sheet(c, const _SettingsSheet());
void showAlarmSheet(BuildContext c, Prayer p) =>
    _sheet(c, _AlarmSheet(prayer: p));

Widget _chips<T>({
  required List<T> items,
  required String Function(T) label,
  required bool Function(T) selected,
  required void Function(T) onTap,
}) {
  return Builder(
    builder: (context) => Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final i in items)
          ChoiceChip(
            label: Text(label(i)),
            selected: selected(i),
            showCheckmark: false,
            labelStyle: TextStyle(
                fontWeight: FontWeight.w600,
                color: selected(i) ? Colors.white : context.ink),
            onSelected: (_) => onTap(i),
          ),
      ],
    ),
  );
}

// ---------------- Location ----------------

class _LocationSheet extends ConsumerStatefulWidget {
  const _LocationSheet();

  @override
  ConsumerState<_LocationSheet> createState() => _LocationSheetState();
}

class _LocationSheetState extends ConsumerState<_LocationSheet> {
  String _q = '';
  bool _busy = false;

  Future<void> _gps() async {
    setState(() => _busy = true);
    final c = await getDeviceLocation();
    if (!mounted) return;
    if (c == null) {
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.locationFailed)));
      return;
    }
    final near = nearestCity(c);
    final name = (near != null && near.$2 < 60)
        ? 'Near ${near.$1.name}'
        : 'My location';
    final country = (near != null && near.$2 < 1200) ? near.$1.cc : null;
    await ref.read(prayerServiceProvider).setLocation(
        name: name, lat: c.lat, lng: c.lng, country: country);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _pick(City c) async {
    await ref
        .read(prayerServiceProvider)
        .setLocation(name: c.name, lat: c.lat, lng: c.lng, country: c.cc);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final q = _q.toLowerCase();
    final list =
        prayerCities.where((c) => c.name.toLowerCase().contains(q)).toList();
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.75,
        child: Column(
          children: [
            ListTile(
              leading: _busy
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.my_location_rounded,
                      color: AppColors.orange),
              title: Text(l.useCurrentLocation,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(l.gpsOffline),
              onTap: _busy ? null : _gps,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                onChanged: (v) => setState(() => _q = v),
                decoration: InputDecoration(
                  hintText: l.searchCity,
                  prefixIcon: const Icon(Icons.search_rounded),
                  filled: true,
                  fillColor: AppColors.card,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: AppColors.border),
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: list.length,
                itemBuilder: (_, i) => ListTile(
                  title: Text(list[i].name),
                  trailing: Text(list[i].cc,
                      style: const TextStyle(color: AppColors.textSecondary)),
                  onTap: () => _pick(list[i]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- Settings ----------------

class _SettingsSheet extends ConsumerWidget {
  const _SettingsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final cfg = ref.watch(prayerConfigProvider);
    final svc = ref.read(prayerServiceProvider);
    const bold = TextStyle(fontWeight: FontWeight.w700);
    const sub = TextStyle(color: AppColors.textSecondary, fontSize: 12);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.prayerSettings,
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          Text(l.calcMethod, style: bold),
          Text(l.calcMethodSub, style: sub),
          const SizedBox(height: 8),
          _chips<PrayerMethod>(
            items: PrayerMethod.values,
            label: (m) => localizedPrayerMethod(l, m.name, m.label),
            selected: (m) => cfg.method == m,
            onTap: svc.setMethod,
          ),
          const SizedBox(height: 18),
          Text(l.madhabTitle, style: bold),
          Text(l.madhabSub, style: sub),
          const SizedBox(height: 8),
          _chips<Madhab>(
            items: Madhab.values,
            label: (m) => madhabName(l, m),
            selected: (m) => cfg.madhab == m,
            onTap: svc.setMadhab,
          ),
          const SizedBox(height: 18),
          Text(l.fineTune, style: bold),
          Text(l.fineTuneSub, style: sub),
          for (final p in Prayer.values)
            Row(
              children: [
                Expanded(child: Text(prayerName(l, p))),
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline_rounded),
                  onPressed: () => svc.setAdjust(p, cfg.adjust(p) - 1),
                ),
                SizedBox(
                  width: 44,
                  child: Text(
                      '${cfg.adjust(p) > 0 ? '+' : ''}${cfg.adjust(p)}',
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.center,
                      style: bold),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline_rounded),
                  onPressed: () => svc.setAdjust(p, cfg.adjust(p) + 1),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

// ---------------- Prayer alarm ----------------

class _AlarmSheet extends ConsumerStatefulWidget {
  final Prayer prayer;
  const _AlarmSheet({required this.prayer});

  @override
  ConsumerState<_AlarmSheet> createState() => _AlarmSheetState();
}

class _AlarmSheetState extends ConsumerState<_AlarmSheet> {
  late bool _on;
  late bool _custom;
  late int _offset;
  late int _hour;
  late int _minute;
  late String _cat;
  late String _tone;

  static const _offsets = [0, 5, 10, 15, 20, 30, 45, 60];
  static const _missions = [
    AlarmCategory.simple,
    AlarmCategory.math,
    AlarmCategory.face,
  ];

  @override
  void initState() {
    super.initState();
    final a = ref.read(prayerConfigProvider).alarm(widget.prayer);
    _on = a.on || a.alarmId == null;
    _custom = a.custom;
    _offset = a.offset;
    _hour = a.customHour;
    _minute = a.customMinute;
    _cat = a.category;
    _tone = a.tone ?? ToneCatalog.azanFor(fajr: widget.prayer == Prayer.fajr);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _hour, minute: _minute),
    );
    if (t != null) {
      setState(() {
        _hour = t.hour;
        _minute = t.minute;
      });
    }
  }

  Future<void> _pickTone() async {
    final picked = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => TonePickerScreen(selected: _tone),
      ),
    );
    if (picked != null) setState(() => _tone = picked);
  }

  Future<void> _save() async {
    await ref.read(prayerServiceProvider).saveAlarm(
          widget.prayer,
          on: _on,
          custom: _custom,
          offset: _offset,
          hour: _hour,
          minute: _minute,
          category: widget.prayer == Prayer.fajr ? _cat : null,
          tone: _tone,
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = widget.prayer;
    final cfg = ref.watch(prayerConfigProvider);
    final now = DateTime.now();
    final next = _on
        ? cfg.nextAlarmTime(p, now,
            offset: _offset, custom: _custom, hour: _hour, minute: _minute)
        : null;
    const bold = TextStyle(fontWeight: FontWeight.w700);
    const tileTitle = TextStyle(fontWeight: FontWeight.w600);

    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 4, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.prayerAlarmTitle(prayerName(l, p)),
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.alarmOn),
              value: _on,
              onChanged: (v) => setState(() => _on = v),
            ),
            if (_on) ...[
              Text(l.alarmTime, style: bold),
              const SizedBox(height: 8),
              _chips<bool>(
                items: const [false, true],
                label: (c) => c ? l.masjidTime : l.autoTime,
                selected: (c) => _custom == c,
                onTap: (c) => setState(() => _custom = c),
              ),
              const SizedBox(height: 10),
              if (_custom)
                Card(
                  margin: EdgeInsets.zero,
                  child: ListTile(
                    leading: const Icon(Icons.access_time_rounded,
                        color: AppColors.orange),
                    title: Text(l.time, style: tileTitle),
                    subtitle: Text(
                        TimeOfDay(hour: _hour, minute: _minute).format(context)),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: _pickTime,
                  ),
                )
              else
                _chips<int>(
                  items: _offsets,
                  label: (o) => o == 0 ? l.atAzan : l.minBefore(o),
                  selected: (o) => _offset == o,
                  onTap: (o) => setState(() => _offset = o),
                ),
              if (p == Prayer.fajr) ...[
                const SizedBox(height: 14),
                Text(l.wakeMission, style: bold),
                const SizedBox(height: 8),
                _chips<AlarmCategory>(
                  items: _missions,
                  label: (m) => localizedCategoryTitle(l, m),
                  selected: (m) => _cat == m.name,
                  onTap: (m) => setState(() => _cat = m.name),
                ),
                const SizedBox(height: 4),
                Text(
                  l.missionNote,
                  style: const TextStyle(
                      color: AppColors.textSecondary, fontSize: 12),
                ),
              ],
              const SizedBox(height: 14),
              Text(l.tone, style: bold),
              const SizedBox(height: 8),
              Card(
                margin: EdgeInsets.zero,
                child: ListTile(
                  leading: const Icon(Icons.music_note_rounded,
                      color: AppColors.orange),
                  title: Text(l.alarmTone, style: tileTitle),
                  subtitle: Text(localizedToneNameByPath(l, _tone)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _pickTone,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                next == null
                    ? l.setLocationFirst
                    : next.day == now.day
                        ? l.nextAlarmToday(clockText(l, next))
                        : l.nextAlarmTomorrow(clockText(l, next)),
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 6),
              Text(
                l.prayerAlarmNote,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 12),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              height: 52,
              width: double.infinity,
              child: FilledButton(
                onPressed: _save,
                child: Text(l.save,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}