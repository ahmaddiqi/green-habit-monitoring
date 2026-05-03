import 'package:go_router/go_router.dart';
import 'package:ecoquest/features/auth/presentation/login_screen.dart';
import 'package:ecoquest/features/teacher/presentation/select_action_screen.dart';
import 'package:ecoquest/features/teacher/presentation/scan_nfc_screen.dart';
import 'package:ecoquest/features/teacher/presentation/tap_result_screen.dart';
import 'package:ecoquest/features/student/presentation/dashboard_screen.dart';
import 'package:ecoquest/features/student/presentation/history_screen.dart';
import 'package:ecoquest/features/student/presentation/leaderboard_screen.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/teacher',
        builder: (context, state) => const SelectActionScreen(),
        routes: [
          GoRoute(
            path: 'scan',
            builder: (context, state) => const ScanNfcScreen(),
          ),
          GoRoute(
            path: 'result',
            builder: (context, state) => const TapResultScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/student',
        builder: (context, state) => const DashboardScreen(),
        routes: [
          GoRoute(
            path: 'history',
            builder: (context, state) => const HistoryScreen(),
          ),
          GoRoute(
            path: 'leaderboard',
            builder: (context, state) => const LeaderboardScreen(),
          ),
        ],
      ),
    ],
  );
}
