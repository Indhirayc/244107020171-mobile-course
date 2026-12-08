import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/telemetry_service.dart';
import '../features/auth/presentation/providers/auth_provider.dart';
import '../routes.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Notify'),
        actions: [
          IconButton(
            onPressed: () {
              ref.read(authStateProvider.notifier).logout();
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Login berhasil',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Selamat datang di Campus Notify'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                unawaited(
                  TelemetryService.logBetaFeatureOpened(
                    screenName: 'home',
                    featureName: 'announcement',
                  ),
                );
                context.go(AppRoutes.announcement('1'));
              },
              child: const Text('Buka Pengumuman'),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () {
                unawaited(
                  TelemetryService.logBetaFeatureOpened(
                    screenName: 'home',
                    featureName: 'debug_fcm',
                  ),
                );
                context.push(AppRoutes.debug);
              },
              child: const Text('Debug FCM'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                unawaited(
                  TelemetryService.logBetaFeatureOpened(
                    screenName: 'home',
                    featureName: 'notes',
                  ),
                );
                context.push(AppRoutes.notes);
              },
              child: const Text('Buka Catatan'),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              icon: const Icon(Icons.smart_toy_outlined),
              onPressed: () {
                unawaited(
                  TelemetryService.logBetaFeatureOpened(
                    screenName: 'home',
                    featureName: 'ai_chat',
                  ),
                );
                context.push(AppRoutes.chat);
              },
              label: const Text('Tanya Asisten AI Kampus'),
            ),
          ],
        ),
      ),
    );
  }
}
