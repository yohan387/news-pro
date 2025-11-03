import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/app/initialization_provider.dart';
import '../../core/logger/app_logger.dart';

import '../../core/controllers/config/config_controllers.dart';
import '../../core/models/config.dart';
import '../auth/login_intro_page.dart';
import '../onboarding/onboarding_page.dart';
import 'components/loading_dependency.dart';
import 'configuration_error_page.dart';
import 'core_error_page.dart';
import 'base_page.dart';

class LoadingAppPage extends ConsumerWidget {
  const LoadingAppPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final config = ref.watch(configProvider);
    Log.info('Config state: $config');

    return config.map(
      data: (data) {
        // Initialize the app when config is loaded
        _initializeApp(ref, data.value, context);

        // Watch the app state
        final appState = ref.watch(appStateProvider);

        return appState.when(
          data: (state) => _buildAppStateUI(state, data.value),
          loading: () => const LoadingDependencies(),
          error: (error, _) {
            Log.fatal(error: error, stackTrace: StackTrace.current);
            return const CoreErrorPage();
          },
        );
      },
      error: (t) => const ConfigErrorPage(),
      loading: (t) => const LoadingDependencies(),
    );
  }

  void _initializeApp(
      WidgetRef ref, NewsProConfig config, BuildContext context) {
    // Start the initialization process
    ref.read(appInitializationProvider.notifier).initialize(
          InitializationArgument(
            config: config,
            context: context,
          ),
        );
  }

  Widget _buildAppStateUI(AppState state, NewsProConfig config) {
    switch (state) {
      case AppState.introNotDone:
        return const OnboardingPage();
      case AppState.consentNotDone:
        if (config.isLoginEnabled) {
          return const LoginIntroPage();
        } else {
          return const EntryPointUI();
        }
      case AppState.loggedIn:
        return const EntryPointUI();
      case AppState.loggedOut:
        return const EntryPointUI();
      case AppState.initializing:
        return const LoadingDependencies();
    }
  }
}
