import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/database/app_database.dart';
import '../../../data/database/database_provider.dart';

final prayerLogsAllProvider = StreamProvider<List<PrayerLogRow>>(
  (ref) => ref.watch(databaseProvider).watchAllPrayerLogs(),
);