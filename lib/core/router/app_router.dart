import 'package:go_router/go_router.dart';
import '../widgets/app_shell.dart';
import '../../features/home/screens/home_screen.dart';
import '../../features/alarms/screens/alarm_list_screen.dart';
import '../../features/alarms/screens/alarm_ring_screen.dart';
import '../../features/routine/screens/routine_screen.dart';
import '../../features/rewards/screens/rewards_screen.dart';
import '../../features/profile/screens/profile_screen.dart';
import '../../features/rewards/screens/alarm_done_screen.dart';
import '../../features/rewards/services/rewards_service.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/home',
  routes: [
    GoRoute(
      path: '/ring/:id',
      builder: (c, s) =>
          AlarmRingScreen(alarmId: int.parse(s.pathParameters['id']!)),
    ),
        GoRoute(
      path: '/dashboard',
      builder: (c, s) => const DashboardScreen(),
    ),
    GoRoute(
      path: '/done',
      builder: (c, s) => AlarmDoneScreen(result: s.extra as AwardResult?),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => AppShell(shell: shell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: '/home', builder: (c, s) => const HomeScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/alarms', builder: (c, s) => const AlarmListScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/routine', builder: (c, s) => const RoutineScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/rewards', builder: (c, s) => const RewardsScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/profile', builder: (c, s) => const ProfileScreen()),
        ]),
      ],
    ),
  ],
);