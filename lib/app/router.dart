import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/history/history_screen.dart';
import '../features/match/match_detail_screen.dart';
import '../features/roster/person_profile_screen.dart';
import '../features/roster/roster_screen.dart';
import '../features/schedule/schedule_screen.dart';
import '../features/scores/scores_screen.dart';
import '../features/settings/settings_screen.dart';
import 'app_shell.dart';

/// Uygulamanın tüm sayfaları ve adresleri.
///
/// StatefulShellRoute: alt menüdeki her sekme kendi gezinme geçmişini
/// korur. Ör. Kadro'da bir profile girip Takvim'e geçersen, Kadro'ya
/// döndüğünde profil sayfası hâlâ açık olur.
final appRouter = GoRouter(
  initialLocation: '/takvim',
  routes: [
    // Maç detayı alt menünün üstünde tam ekran açılır (sekmelerden ve bildirimden).
    GoRoute(
      path: '/mac/:id',
      builder: (_, state) => MatchDetailScreen(id: state.pathParameters['id']!),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(routes: [
          GoRoute(path: '/takvim', builder: (_, _) => const ScheduleScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/skorlar', builder: (_, _) => const ScoresScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/gecmis', builder: (_, _) => const HistoryScreen()),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(
            path: '/kadro',
            builder: (_, _) => const RosterScreen(),
            routes: [
              // /kadro/p1 gibi: kişi profil sayfası
              GoRoute(
                path: ':id',
                builder: (_, state) => PersonProfileScreen(id: state.pathParameters['id']!),
              ),
            ],
          ),
        ]),
        StatefulShellBranch(routes: [
          GoRoute(path: '/ayarlar', builder: (_, _) => const SettingsScreen()),
        ]),
      ],
    ),
  ],
  errorBuilder: (_, state) => Scaffold(
    body: Center(child: Text('Sayfa bulunamadı: ${state.uri}')),
  ),
);
