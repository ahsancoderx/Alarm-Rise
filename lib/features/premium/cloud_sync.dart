import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/rewards_logic.dart';
import '../../data/database/app_database.dart';
import '../../data/database/database_provider.dart';
import '../dashboard/providers/dashboard_providers.dart';
import '../rewards/providers/rewards_providers.dart';
import '../routine/providers/habit_providers.dart';
import 'premium_providers.dart';

enum SyncStatus { idle, syncing, done, error, needsSignIn }

class CloudSyncState {
  final SyncStatus status;
  final DateTime? last;
  const CloudSyncState({this.status = SyncStatus.idle, this.last});
}

final cloudSyncProvider =
    NotifierProvider<CloudSyncController, CloudSyncState>(
        CloudSyncController.new);

class CloudSyncController extends Notifier<CloudSyncState> {
  Timer? _debounce;

  @override
  CloudSyncState build() {
    ref.onDispose(() => _debounce?.cancel());
    ref.listen(xpEventsProvider, (_, __) => _schedule());
    ref.listen<bool>(isPremiumProvider, (prev, next) {
      if (next && prev != true) _schedule();
    });
    return const CloudSyncState();
  }

  void _schedule() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(seconds: 4), sync);
  }

  /// Sirf premium + signed-in user ka data upload hota hai.
  Future<void> sync({bool full = false}) async {
    if (!ref.read(isPremiumProvider)) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      state = CloudSyncState(status: SyncStatus.needsSignIn, last: state.last);
      return;
    }
    if (state.status == SyncStatus.syncing) return;
    state = CloudSyncState(status: SyncStatus.syncing, last: state.last);

    try {
      final settings =
          ref.read(settingsMapProvider).value ?? const <String, String>{};
      final doFull = full || settings['cloud_full'] != user.uid;

      await CloudSync.backup(
        uid: user.uid,
        events: ref.read(xpEventsProvider).value ?? const <XpEventRow>[],
        prayers:
            ref.read(prayerLogsAllProvider).value ?? const <PrayerLogRow>[],
        habits: ref.read(habitViewsProvider),
        recentOnly: !doFull,
      );
      if (doFull) {
        await ref.read(databaseProvider).setSetting('cloud_full', user.uid);
      }
      state = CloudSyncState(status: SyncStatus.done, last: DateTime.now());
    } catch (_) {
      state = CloudSyncState(status: SyncStatus.error, last: state.last);
    }
  }
}

class CloudSync {
  static Future<void> backup({
    required String uid,
    required List<XpEventRow> events,
    required List<PrayerLogRow> prayers,
    required List<HabitView> habits,
    required bool recentOnly,
  }) async {
    final fs = FirebaseFirestore.instance;
    final root = fs.collection('users').doc(uid);
    final col = root.collection('days');

    final evBy = <String, List<Map<String, dynamic>>>{};
    final prBy = <String, List<String>>{};
    final hbBy = <String, List<int>>{};

    for (final e in events) {
      (evBy[e.day] ??= []).add({
        'kind': e.kind,
        'title': e.title,
        'xp': e.xp,
        'coins': e.coins,
        'refKey': e.refKey,
        'at': Timestamp.fromDate(e.createdAt),
      });
    }
    for (final p in prayers) {
      (prBy[p.day] ??= []).add(p.prayer);
    }
    for (final v in habits) {
      for (final d in v.days) {
        (hbBy[d] ??= []).add(v.habit.id);
      }
    }

    final Set<String> target;
    if (recentOnly) {
      final now = DateTime.now();
      target = {
        for (var i = 0; i < 3; i++)
          dayKey(DateTime(now.year, now.month, now.day - i))
      };
    } else {
      target = {...evBy.keys, ...prBy.keys, ...hbBy.keys};
    }

    var batch = fs.batch();
    var n = 0;
    Future<void> flush() async {
      await batch.commit();
      batch = fs.batch();
      n = 0;
    }

    for (final k in target) {
      final ev = evBy[k] ?? const <Map<String, dynamic>>[];
      final pr = prBy[k] ?? const <String>[];
      final hb = hbBy[k] ?? const <int>[];
      final ref = col.doc(k);

      if (ev.isEmpty && pr.isEmpty && hb.isEmpty) {
        // Din khali ho gaya (jaise habit untick): cloud se bhi hata do.
        if (!recentOnly) continue;
        batch.delete(ref);
      } else {
        batch.set(ref, {
          'day': k,
          'xp': ev.fold<int>(0, (s, e) => s + (e['xp'] as int)),
          'events': ev,
          'prayers': pr,
          'habits': hb,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      if (++n >= 400) await flush();
    }

    batch.set(root.collection('meta').doc('habits'), {
      'items': [
        for (final v in habits)
          {
            'id': v.habit.id,
            'name': v.habit.name,
            'icon': v.habit.icon,
            'xp': v.habit.xp,
            'created': Timestamp.fromDate(v.habit.createdAt),
          }
      ],
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.set(
      root,
      {'lastBackup': FieldValue.serverTimestamp()},
      SetOptions(merge: true),
    );
    await batch.commit();
  }
}