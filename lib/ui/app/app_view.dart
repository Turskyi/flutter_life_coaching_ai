import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:authentication_repository/authentication_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:lifecoach/application_services/blocs/authentication/bloc/authentication_bloc.dart';
import 'package:lifecoach/application_services/blocs/chat/bloc/chat_bloc.dart';
import 'package:lifecoach/domain_services/settings_repository.dart';
import 'package:lifecoach/env/env.dart';
import 'package:lifecoach/infrastructure/data_sources/local/local_data_source.dart';
import 'package:lifecoach/infrastructure/services/theme_service.dart';
import 'package:lifecoach/res/app_theme.dart';
import 'package:lifecoach/res/constants.dart' as constants;
import 'package:lifecoach/router/app_route.dart';
import 'package:lifecoach/router/widget_question_chat_route_arguments.dart';
import 'package:lifecoach/ui/goals/goals_page.dart';
import 'package:lifecoach/ui/home/home_page.dart';
import 'package:lifecoach/ui/sign_in/reset_password_page.dart';
import 'package:lifecoach/ui/sign_up/code_page.dart';
import 'package:lifecoach/ui/splash_page.dart';
import 'package:resend/resend.dart';

/// [AppView] is a [StatefulWidget] because it maintains a [GlobalKey] which is
/// used to access the [NavigatorState]. By default, [AppView] will render the
/// [SplashPage] and it uses [BlocListener] to navigate to different pages
/// based on changes in the [AuthenticationState].
/// Upon a successful `signIn` request, the state of the [AuthenticationBloc]
/// will change to authenticated and the user will be navigated to the
/// [GoalsPage] where we display the user’s goals as well as a button to
/// sign out.
@immutable
class AppView extends StatefulWidget {
  const AppView({
    required this.localDataSource,
    required this.settingsRepository,
    required this.authenticationBloc,
    required this.chatBloc,
    required this.routeMap,
    required this.themeService,
    super.key,
  });

  final AuthenticationBloc authenticationBloc;
  final ChatBloc chatBloc;
  final LocalDataSource localDataSource;
  final SettingsRepository settingsRepository;
  final Map<String, WidgetBuilder> routeMap;
  final ThemeService themeService;

  @override
  State<AppView> createState() => _AppViewState();
}

class _AppViewState extends State<AppView> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _uriSubscription;
  String? _lastWidgetQuestionLink;
  DateTime? _lastWidgetQuestionLinkTime;

  NavigatorState? get _navigator => _navigatorKey.currentState;

  @override
  void initState() {
    super.initState();
    _uriSubscription = _appLinks.uriLinkStream.listen(
      _handleIncomingUri,
      onError: (Object error, StackTrace stackTrace) {
        debugPrint(
          'Life Coach widget link stream failed: $error\\n$stackTrace',
        );
      },
    );
    unawaited(
      _appLinks
          .getInitialLink()
          .then((Uri? uri) {
            if (uri != null) _handleIncomingUri(uri);
          })
          .catchError((Object error, StackTrace stackTrace) {
            debugPrint(
              'Could not read initial widget link: $error\\n$stackTrace',
            );
          }),
    );
  }

  void _handleIncomingUri(Uri uri) {
    if (uri.scheme != 'lifecoaching' ||
        uri.host != 'chat' ||
        uri.path != '/question') {
      return;
    }
    final String? questionId = uri.queryParameters['questionId'];
    final String? instanceId = uri.queryParameters['instanceId'];
    if (questionId == null ||
        questionId.isEmpty ||
        instanceId == null ||
        instanceId.isEmpty) {
      debugPrint('Ignored Life Coach widget link with missing IDs: $uri');
      return;
    }

    final String linkKey = '$questionId:$instanceId';
    final DateTime now = DateTime.now();
    if (_lastWidgetQuestionLink == linkKey &&
        _lastWidgetQuestionLinkTime != null &&
        now.difference(_lastWidgetQuestionLinkTime!) <
            const Duration(seconds: 2)) {
      return;
    }
    _lastWidgetQuestionLink = linkKey;
    _lastWidgetQuestionLinkTime = now;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _navigator?.pushNamed(
        AppRoute.chat.path,
        arguments: WidgetQuestionChatRouteArguments(
          questionId: questionId,
          instanceId: instanceId,
        ),
      );
    });
  }

  @override
  void dispose() {
    _uriSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Resend(apiKey: Env.resendApiKey);

    final LocalizationDelegate localizationDelegate = LocalizedApp.of(
      context,
    ).delegate;

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: widget.themeService.themeNotifier,
      builder: (BuildContext context, ThemeMode themeMode, Widget? child) {
        return LocalizationProvider(
          state: LocalizationProvider.of(context).state,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            title: constants.appName,
            initialRoute: AppRoute.home.path,
            routes: widget.routeMap,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            navigatorKey: _navigatorKey,
            localizationsDelegates: <LocalizationsDelegate<dynamic>>[
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              localizationDelegate,
            ],
            supportedLocales: localizationDelegate.supportedLocales,
            locale: localizationDelegate.currentLocale,
            builder: (BuildContext _, Widget? child) {
              return BlocListener<AuthenticationBloc, AuthenticationState>(
                listener: _authenticationBlocStateListener,
                child: BlocBuilder<AuthenticationBloc, AuthenticationState>(
                  buildWhen:
                      (
                        AuthenticationState previous,
                        AuthenticationState current,
                      ) {
                        return previous.status is UnknownAuthenticationStatus &&
                            current.status is! UnknownAuthenticationStatus;
                      },
                  builder: (BuildContext context, AuthenticationState state) {
                    // Check initial state once status is known
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (state.status is AuthenticatedStatus) {
                        _authenticationBlocStateListener(context, state);
                      }
                    });
                    return child!;
                  },
                ),
              );
            },
            onGenerateRoute: (RouteSettings _) => SplashPage.route(),
          ),
        );
      },
    );
  }

  void _authenticationBlocStateListener(
    BuildContext context,
    AuthenticationState state,
  ) {
    final AuthenticationStatus status = state.status;

    String? currentRouteName;
    _navigator?.popUntil((Route<dynamic> route) {
      currentRouteName = route.settings.name;
      return true;
    });

    switch (status) {
      case CodeAuthenticationStatus():
        _navigator?.pushAndRemoveUntil<void>(
          CodePage.route(email: status.email),
          (Route<void> _) => false,
        );
      case ResetPasswordAuthenticationStatus():
        _navigator?.push(ResetPasswordPage.route(email: status.email));
        break;
      case DeletingAuthenticatedUserStatus():
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(translate('account_deletion'))));
      case AuthenticatedStatus():
        final bool isOnGuestRoute =
            currentRouteName == AppRoute.home.path ||
            currentRouteName == AppRoute.signIn.path ||
            currentRouteName == AppRoute.signUp.path ||
            currentRouteName == null;

        if (isOnGuestRoute) {
          _navigator?.pushAndRemoveUntil<void>(
            GoalsPage.route(widget.authenticationBloc),
            (Route<void> _) => false,
          );
        }
      case UnauthenticatedStatus():
        if (currentRouteName != AppRoute.chat.path) {
          widget.chatBloc.add(const ClearChatHistoryEvent());
        }
        final List<String> publicRoutes = <String>[
          AppRoute.home.path,
          AppRoute.about.path,
          AppRoute.support.path,
          AppRoute.privacyPolity.path,
          AppRoute.signIn.path,
          AppRoute.signUp.path,
          AppRoute.chat.path,
          AppRoute.resetPassword.path,
          AppRoute.instruction.path,
        ];

        final bool isPublicRoute = publicRoutes.contains(currentRouteName);

        if (!isPublicRoute) {
          _navigator?.pushAndRemoveUntil<void>(
            HomePage.route(widget.settingsRepository),
            (Route<void> _) => false,
          );
        }

        if (status.message.isNotEmpty) {
          final String message = status.message;
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(message)));
        }
      case UnknownAuthenticationStatus():
        break;
    }
  }
}
