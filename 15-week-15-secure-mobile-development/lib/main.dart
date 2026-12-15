import 'dart:async';
import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/debug_log.dart';
import 'messaging/push_service.dart';
import 'pages/announcement_page.dart';
import 'pages/debug_page.dart';
import 'pages/home_page.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'routes.dart';
import 'features/notes/presentation/pages/notes_page.dart';
import 'features/chat/presentation/chat_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  // Tangkap error Flutter sinkron/UI dan error asinkron platform ke Crashlytics.
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;
  PlatformDispatcher.instance.onError = (error, stack) {
    FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    return true;
  };

  registerBackgroundHandler();

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key, this.enableMessaging = true});

  final bool enableMessaging;

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  late final GoRouter router;
  String? _pendingNotificationRoute;

  @override
  void initState() {
    super.initState();

    router = GoRouter(
      initialLocation: AppRoutes.login,
      redirect: (context, state) {
        final authState = ref.read(authStateProvider);

        if (authState.isLoading) {
          return null;
        }

        final loggedIn = authState.asData?.value ?? false;
        final goingLogin = state.matchedLocation == AppRoutes.login;

        if (!loggedIn) {
          return goingLogin ? null : AppRoutes.login;
        }

        // Setelah login siap, buka tujuan notifikasi yang disimpan.
        final pendingRoute = _pendingNotificationRoute;

        if (pendingRoute != null) {
          _pendingNotificationRoute = null;

          if (state.matchedLocation != pendingRoute) {
            return pendingRoute;
          }

          return null;
        }

        if (goingLogin) {
          return AppRoutes.home;
        }

        return null;
      },
      routes: [
        GoRoute(
          path: AppRoutes.notes,
          builder: (context, state) => const NotesPage(),
        ),
        GoRoute(
          path: AppRoutes.chat,
          builder: (context, state) => const ChatScreen(),
        ),
        GoRoute(
          path: AppRoutes.login,
          builder: (context, state) => const LoginPage(),
        ),
        GoRoute(
          path: AppRoutes.home,
          builder: (context, state) => const HomePage(),
        ),
        GoRoute(
          path: AppRoutes.debug,
          builder: (context, state) => const DebugPage(),
        ),
        GoRoute(
          path: AppRoutes.announcementPattern,
          builder: (context, state) {
            return AnnouncementPage(id: state.pathParameters['id'] ?? '');
          },
        ),
      ],
    );

    if (widget.enableMessaging) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        unawaited(_initMessaging());
      });
    }
  } // Menutup fungsi initState()

  Future<void> _initMessaging() async {
    try {
      void goFromNotification(String route) {
        if (!mounted) return;

        // Simpan tujuan, lalu minta router memeriksa status login.
        _pendingNotificationRoute = route;
        router.refresh();
      }

      await initLocalNotifications(goFromNotification);
      await listenForeground(goFromNotification);

      // Proses notifikasi yang membuka aplikasi dari terminated.
      await handleTerminated(goFromNotification);

      final granted = await requestNotificationPermission();

      if (!granted) {
        logDebug('Izin notifikasi belum diberikan.');
        return;
      }

      logDebug('Izin notifikasi diberikan.');

      await initFcmToken(
        onToken: (token) async {
          logDebug('Token FCM diterima; backend belum dikonfigurasi.');
        },
      );

      logDebug('Inisialisasi FCM dan notifikasi lokal selesai.');
    } catch (error) {
      logDebug('Inisialisasi messaging gagal: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(authStateProvider, (previous, next) {
      router.refresh();
    });

    return MaterialApp.router(
      title: 'Campus Notify',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
    );
  }

  @override
  void dispose() {
    unawaited(disposeMessageListeners());
    unawaited(disposeFcmToken());

    router.dispose();
    super.dispose();
  }
}
