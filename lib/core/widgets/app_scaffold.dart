import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/providers/auth_providers.dart';
import '../config/app_config.dart';
import '../theme/theme_provider.dart';
import 'app_sidebar.dart';

class AppScaffold extends ConsumerWidget {
  const AppScaffold({
    required this.title,
    required this.body,
    super.key,
    this.actions,
    this.floatingActionButton,
  });

  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final double width = MediaQuery.sizeOf(context).width;
    final bool isDesktopLayout = width >= AppConfig.desktopBreakpoint;
    final bool isTabletLayout =
        !isDesktopLayout && width >= AppConfig.tabletBreakpoint;
    final ThemeMode currentMode = ref.watch(themeModeProvider);

    final Widget themeButton = IconButton(
      tooltip: currentMode == ThemeMode.dark
          ? 'Cambiar a tema claro'
          : currentMode == ThemeMode.light
          ? 'Usar tema del sistema'
          : 'Cambiar a tema oscuro',
      icon: Icon(
        currentMode == ThemeMode.dark
            ? Icons.light_mode_outlined
            : currentMode == ThemeMode.light
            ? Icons.brightness_auto_outlined
            : Icons.dark_mode_outlined,
      ),
      onPressed: () {
        final ThemeMode next = currentMode == ThemeMode.system
            ? ThemeMode.light
            : currentMode == ThemeMode.light
            ? ThemeMode.dark
            : ThemeMode.system;
        ref.read(themeModeProvider.notifier).setMode(next);
      },
    );

    final List<Widget> appBarActions = <Widget>[
      ...?actions,
      themeButton,
      IconButton(
        tooltip: 'Cerrar sesión',
        icon: const Icon(Icons.logout_rounded),
        onPressed: () =>
            ref.read(authControllerProvider.notifier).signOut(),
      ),
      const SizedBox(width: 8),
    ];

    final Widget bodyWithFabPadding = floatingActionButton != null
        ? Padding(
      padding: const EdgeInsets.only(bottom: 88),
      child: body,
    )
        : body;

    if (isDesktopLayout || isTabletLayout) {
      return Scaffold(
        body: Row(
          children: <Widget>[
            AppSidebar(extended: isDesktopLayout),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  AppBar(
                    title: Text(title),
                    actions: appBarActions,
                    automaticallyImplyLeading: false,
                  ),
                  Expanded(child: bodyWithFabPadding),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: floatingActionButton,
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(title), actions: appBarActions),
      drawer: const Drawer(child: AppSidebar()),
      body: bodyWithFabPadding,
      floatingActionButton: floatingActionButton,
    );
  }
}