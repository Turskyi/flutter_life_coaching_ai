import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_translate/flutter_translate.dart';
import 'package:lifecoach/application_services/blocs/goals/goals_bloc.dart';
import 'package:lifecoach/router/app_route.dart';

class GoalsAppBar extends StatelessWidget implements PreferredSizeWidget {
  const GoalsAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    // This registers a dependency on the localization provider,
    // triggering a rebuild when changeLocale is called.
    LocalizationProvider.of(context).state;

    return AppBar(
      title: Text(translate('goals.title')),
      actions: <Widget>[
        IconButton(
          icon: const Icon(Icons.refresh),
          tooltip: translate('goals.refresh'),
          onPressed: () => context.read<GoalsBloc>().add(const LoadGoals()),
        ),
        IconButton(
          icon: const Icon(Icons.chat_bubble_outline),
          tooltip: translate('chat.title'),
          onPressed: () async {
            await Navigator.pushNamed(context, AppRoute.chat.path);
            if (context.mounted) {
              context.read<GoalsBloc>().add(const LoadGoals());
            }
          },
        ),
      ],
    );
  }
}
