import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'features/inference/query_audio_screen.dart';
import 'features/login/login_screen.dart';
import 'features/result/result_screen.dart';
import 'features/soundlist/support_audio_screen.dart';
import 'features/support_audio_detail/support_audio_detail_screen.dart';
import 'features/upload/upload_screen.dart';
import 'utils/sharedprefs.dart';

enum Routes {
  main(name: 'Main'),
  upload(name: 'Upload'),
  soundList(name: 'SoundList'),
  query(name: 'Query'),
  result(name: 'Result'),
  supportDetail(name: 'SupportDetail'),
  login(name: 'Login');

  final String name;

  const Routes({required this.name});
}

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey();
final routerProvider = Provider((ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: SharedPrefs.getString("auth_key") == null ? '/' : '/main',
    routes: [
      GoRoute(
        path: '/',
        name: Routes.login.name,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/main',
        name: Routes.main.name,
        builder: (context, state) => const SupportAudioScreen(),
        routes: [
          GoRoute(
            path: 'upload',
            name: Routes.upload.name,
            builder: (context, state) => UploadScreen(
              supportAudioId: state.extra is int ? state.extra as int : null,
            ),
          ),
          GoRoute(
            path: 'query_audio',
            name: Routes.query.name,
            builder: (context, state) => QueryAudioScreen(
              supportAudioId: state.extra is int ? state.extra as int : null,
            ),
            routes: [
              GoRoute(
                path: 'result',
                name: Routes.result.name,
                builder: (context, state) => ResultScreen(
                  queryAudioId: state.extra is int ? state.extra as int : null,
                ),
              ),
              GoRoute(
                path: 'support_detail',
                name: Routes.supportDetail.name,
                builder: (context, state) => SupportAudioDetailScreen(
                  supportAudioId: state.extra is int
                      ? state.extra as int
                      : null,
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
