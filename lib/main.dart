import 'dart:core';

import 'package:authentication_repository/authentication_repository.dart';
import 'package:feedback/feedback.dart';
import 'package:flutter/material.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:get_it/get_it.dart';
import 'package:lifecoach/application_services/blocs/authentication/bloc/authentication_bloc.dart';
import 'package:lifecoach/application_services/interactors/initialize_app_language_use_case.dart';
import 'package:lifecoach/di/injector.dart' as di;
import 'package:lifecoach/di/injector.dart';
import 'package:lifecoach/domain_services/settings_repository.dart';
import 'package:lifecoach/infrastructure/data_sources/local/local_data_source.dart';
import 'package:lifecoach/infrastructure/services/theme_service.dart';
import 'package:lifecoach/infrastructure/services/widget_question_service.dart';
import 'package:lifecoach/localization/localization_delelegate_getter.dart'
    as localization;
import 'package:lifecoach/router/router.dart' as router;
import 'package:lifecoach/ui/app/app.dart';
import 'package:lifecoach/ui/feedback/feedback_form.dart';
import 'package:models/models.dart';

import 'application_services/blocs/chat/bloc/chat_bloc.dart';
import 'application_services/blocs/goals/goals_bloc.dart';

/// The [main] is the ultimate detail - the lowest-level policy.
/// It is the initial entry point of the system.
/// Nothing, other than the operating system, depends on it.
/// Here we should [injectDependencies] by a dependency injection framework.
/// The [main] is a dirty low-level module in the outermost circle of the onion
/// architecture.
/// Think of [main] as a plugin to the [App] - a plugin that sets
/// up the initial conditions and configurations, gathers all the outside
/// resources, and then hands control over to the high-level policy of the
/// [App].
/// When [main] is released, it has utterly no effect on any of the other
/// components in the system. They don’t know about [main], and they don’t care
/// when it changes.
Future<void> main() async {
  // Ensure that the Flutter engine is initialized, to avoid errors with
  // `SharedPreferences` dependencies initialization.
  WidgetsFlutterBinding.ensureInitialized();

  // Keep `GetIt` usage at the composition root on purpose.
  // Right now `injectable` generates registrations directly for `GetIt`,
  // so introducing a local `Dependencies` abstraction here would only proxy
  // `get<T>()` without reducing real coupling. If we later move away from
  // `GetIt`, we should replace this whole composition-root wiring (not wrap it)
  // and keep the rest of the app injected through constructors as it is now.
  // Initialize dependency injection and wait for `SharedPreferences`.
  final GetIt dependencies = await di.injectDependencies();

  final LocalDataSource localDataSource = dependencies.get<LocalDataSource>();
  final SettingsRepository settingsRepository = dependencies
      .get<SettingsRepository>();

  // Keep `LocalizationDelegate` out of `GetIt`.
  // It is app-bootstrap configuration from `flutter_translate`, initialized
  // once before `runApp`, and not a reusable domain/infrastructure service.
  // Registering it in DI would add container indirection without practical
  // benefit and would blur the boundary between startup wiring and services.
  final LocalizationDelegate localizationDelegate = await localization
      .getLocalizationDelegate();

  final Language language = settingsRepository.getLanguage();

  // Keep this use case created in-place for startup orchestration.
  // It belongs to app bootstrap (one-time pre-`runApp` flow), while long-lived
  // services/blocs are what we register in `GetIt`.
  final InitializeAppLanguageUseCase initializeAppLanguageUseCase =
      InitializeAppLanguageUseCase(localDataSource, localizationDelegate);

  // Resolve and apply initial app language using the dedicated use case.
  final Language resolvedLanguage = await initializeAppLanguageUseCase.call(
    fallback: language,
  );
  final WidgetQuestionService widgetQuestionService = dependencies
      .get<WidgetQuestionService>();
  await widgetQuestionService.syncLanguage(resolvedLanguage.isoLanguageCode);

  final AuthenticationRepository authenticationRepository = dependencies
      .get<AuthenticationRepository>();

  final AuthenticationBloc authenticationBloc = dependencies
      .get<AuthenticationBloc>();

  final ChatBloc chatBloc = dependencies.get<ChatBloc>();

  final GoalsBloc goalsBloc = dependencies.get<GoalsBloc>();

  final ThemeService themeService = dependencies.get<ThemeService>();

  final Map<String, WidgetBuilder> routeMap = router.buildAppRoutes(
    chatBloc: chatBloc,
    goalsBloc: goalsBloc,
    settingsRepository: settingsRepository,
  );

  runApp(
    LocalizedApp(
      localizationDelegate,
      BetterFeedback(
        feedbackBuilder:
            (
              BuildContext _,
              OnSubmit onSubmit,
              ScrollController? scrollController,
            ) {
              return FeedbackForm(
                onSubmit: onSubmit,
                scrollController: scrollController,
              );
            },
        child: App(
          authenticationRepository: authenticationRepository,
          authenticationBloc: authenticationBloc,
          chatBloc: chatBloc,
          localDataSource: localDataSource,
          settingsRepository: settingsRepository,
          routeMap: routeMap,
          themeService: themeService,
        ),
      ),
    ),
  );
}
