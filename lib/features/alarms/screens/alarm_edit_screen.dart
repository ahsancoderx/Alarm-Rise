import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/l10n_ext.dart';
import '../../../data/models/alarm.dart';
import '../../../data/models/alarm_category.dart';
import '../providers/alarms_provider.dart';
import '../widgets/reference_photo_picker.dart';
import '../../../data/models/fitness_exercise.dart';
import '../widgets/workout_picker.dart';
import '../../../core/services/tone_catalog.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../missions/hunt/hunt_item_picker.dart';
import '../../../core/utils/motivation_bank.dart';
import '../../premium/premium_screen.dart';
import '../../premium/premium_widgets.dart';
import 'tone_picker_screen.dart';

class AlarmEditScreen extends ConsumerStatefulWidget {
  final Alarm? alarm;
  final AlarmCategory? category;
  final FitnessExercise? exercise;

  const AlarmEditScreen({super.key, this.alarm, this.category, this.exercise});

  @override
  ConsumerState<AlarmEditScreen> createState() => _AlarmEditScreenState();
}

class _AlarmEditScreenState extends ConsumerState<AlarmEditScreen> {
  late AlarmCategory _category;
  late TimeOfDay _time;
  late Set<int> _days;
  late String _tone;
  late bool _vibrate;
  late TextEditingController _label;
  String _refPhoto = '';
  String _refLabels = '';
  String _huntItem = ''; // '' = random
  FitnessExercise _exercise = FitnessExercise.squats;
  int _reps = 10;

  bool get _isEdit => widget.alarm != null;

  @override
  void initState() {
    super.initState();
    final a = widget.alarm;
    _category = a?.category ?? widget.category ?? AlarmCategory.simple;
    _time = a == null
        ? const TimeOfDay(hour: 7, minute: 0)
        : TimeOfDay(hour: a.hour, minute: a.minute);
    _days = {...?a?.days};
    _tone = a?.tone ?? ToneCatalog.fallbackAsset;
    _vibrate = a?.vibrate ?? true;
    _label = TextEditingController(text: a?.label ?? '');
    _refPhoto = a?.referencePhoto ?? '';
    _refLabels = a?.referenceLabels ?? '';
    _huntItem = a?.huntItemId ?? '';
    _exercise = a?.workout ?? widget.exercise ?? FitnessExercise.squats;
    _reps = _category == AlarmCategory.typing
        ? typingLines(a?.reps ?? 2)
        : _category == AlarmCategory.shake
            ? (a?.reps ?? 30)
            : (a?.reps ?? _exercise.defaultReps);
  }

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _pickTone() async {
    final picked = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => TonePickerScreen(selected: _tone),
      ),
    );
    if (picked != null) setState(() => _tone = picked);
  }

  static final _cameraCategories = {
    AlarmCategory.face,
    AlarmCategory.fitness,
    AlarmCategory.sky,
    AlarmCategory.room,
  };
  static const _premiumCategories = {
    AlarmCategory.fitness,
    AlarmCategory.hunt,
    AlarmCategory.sky,
  };

  Future<void> _save() async {
    // Premium checks (pehle, taake free user ko foran Premium screen mile)
    if (_premiumCategories.contains(_category) &&
        !requirePremium(context, ref)) {
      return;
    }
    if (isPremiumTonePath(_tone) && !requirePremium(context, ref)) {
      return;
    }

    if (_category == AlarmCategory.room && _refPhoto.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.takeRefPhotoFirst)),
      );
      return;
    }
    if (_cameraCategories.contains(_category)) {
      await Permission.camera.request(); // subah ke waqt popup na aaye
      if (!mounted) return;
    }

    final notifier = ref.read(alarmsProvider.notifier);
    notifier.save(Alarm(
      id: widget.alarm?.id ?? notifier.nextId(),
      hour: _time.hour,
      minute: _time.minute,
      days: _days,
      category: _category,
      tone: _tone,
      vibrate: _vibrate,
      label: _label.text.trim(),
      enabled: widget.alarm?.enabled ?? true,
      referencePhoto: _refPhoto,
      referenceLabels: _category == AlarmCategory.hunt ? _huntItem : _refLabels,
      exercise: _exercise.name,
      reps: _reps,
    ));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final preview = Alarm(id: 0, hour: _time.hour, minute: _time.minute);

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? l.editAlarm : l.newAlarm)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Category badge
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: _category.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(_category.icon, color: _category.color, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      localizedCategoryTitle(l, _category),
                      style: TextStyle(
                        color: _category.color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (_premiumCategories.contains(_category)) ...[
                      const SizedBox(width: 10),
                      const PremiumBadge(),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Time
          Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: _pickTime,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      preview.timeText,
                      style: const TextStyle(
                        fontSize: 72,
                        fontWeight: FontWeight.w800,
                        height: 1,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        preview.period,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: AppColors.orange,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Repeat
          const SizedBox(height: 24),
          _SectionTitle(l.repeat),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(7, (i) {
              final day = i + 1;
              final selected = _days.contains(day);
              // 2024-01-01 Monday tha, is liye day 1..7 = Mon..Sun
              final name =
                  DateFormat.E(l.localeName).format(DateTime(2024, 1, day));
              return FilterChip(
                label: Text(name),
                selected: selected,
                showCheckmark: false,
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : context.ink,
                ),
                onSelected: (v) => setState(() {
                  v ? _days.add(day) : _days.remove(day);
                }),
              );
            }),
          ),
          const SizedBox(height: 4),
          Text(
            Alarm(id: 0, hour: 0, minute: 0, days: _days).repeatText,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          if (_category == AlarmCategory.room) ...[
            const SizedBox(height: 24),
            _SectionTitle(l.referenceSpot),
            ReferencePhotoPicker(
              path: _refPhoto,
              onPicked: (path, labels) => setState(() {
                _refPhoto = path;
                _refLabels = labels;
              }),
            ),
          ],
          if (_category == AlarmCategory.fitness) ...[
            const SizedBox(height: 24),
            _SectionTitle(l.workout),
            WorkoutPicker(
              exercise: _exercise,
              reps: _reps,
              onExercise: (e) => setState(() => _exercise = e),
              onReps: (r) => setState(() => _reps = r),
            ),
          ],
          if (_category == AlarmCategory.hunt) ...[
            const SizedBox(height: 24),
            HuntItemPicker(
              selectedId: _huntItem,
              onChanged: (id) => setState(() => _huntItem = id),
            ),
          ],
          if (_category == AlarmCategory.typing) ...[
            const SizedBox(height: 24),
            _SectionTitle(l.typingLines),
            Wrap(
              spacing: 8,
              children: [
                for (final n in const [1, 2, 3, 5])
                  ChoiceChip(
                    label: Text(l.linesCount(n)),
                    selected: _reps == n,
                    onSelected: (_) => setState(() => _reps = n),
                    showCheckmark: false,
                     selectedColor: AppColors.orange,
                     labelStyle: TextStyle(
                     fontWeight: FontWeight.w700,
                      color: _reps == n ? Colors.white : AppColors.orange,
),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              l.linesMatchTime,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
          ],
          if (_category == AlarmCategory.shake) ...[
  const SizedBox(height: 24),
  Wrap(
    spacing: 8,
    children: [
      for (final n in const [20, 30, 50])
        ChoiceChip(
          label: Text(l.shakeSwings(n)),
          selected: _reps == n,
          showCheckmark: false,
          selectedColor: AppColors.orange,
          labelStyle: TextStyle(
            fontWeight: FontWeight.w700,
            color: _reps == n ? Colors.white : AppColors.orange,
          ),
          onSelected: (_) => setState(() => _reps = n),
        ),
    ],
  ),
],
          // Tone and vibration
          const SizedBox(height: 24),
          _SectionTitle(l.sound),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.music_note_rounded,
                      color: AppColors.orange),
                  title: Text(l.alarmTone,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(localizedToneNameByPath(l, _tone)),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _pickTone,
                ),
                const Divider(height: 1, color: AppColors.border),
                SwitchListTile(
                  secondary: const Icon(Icons.vibration_rounded,
                      color: AppColors.orange),
                  title: Text(l.vibration,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  value: _vibrate,
                  onChanged: (v) => setState(() => _vibrate = v),
                ),
              ],
            ),
          ),

          // Label
          const SizedBox(height: 24),
          _SectionTitle(l.label),
          TextField(
            controller: _label,
            maxLength: 30,
            decoration: InputDecoration(
              hintText: l.labelHint,
              filled: true,
              fillColor: AppColors.card,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),

          const SizedBox(height: 16),
          SizedBox(
            height: 56,
            child: FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
              ),
              child: Text(
                l.saveAlarm,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}