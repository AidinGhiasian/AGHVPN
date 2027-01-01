import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../l10n/strings.dart';
import 'cf_accounts_page.dart';
import 'dns_page.dart';
import 'home_page.dart';
import 'log_page.dart';
import 'network_page.dart';
import 'settings_page.dart';
import 'speed_test_page.dart';

/// The app's seven sections in one bottom navigation bar. Each page keeps its own
/// AppBar; the bar stays on the shell so switching sections keeps every page's state.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  static const _pages = <Widget>[
    HomePage(), // Dashboard
    CfAccountsPage(), // Servers
    DnsPage(), // Configuration (DNS; IPv6 is in the same stored settings)
    NetworkPage(), // Network
    SettingsPage(), // Preferences (language, theme, notifications, auto-connect...)
    LogPage(), // Diagnostics (service and connection logs, errors)
    SpeedTestPage(), // Speed test
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        height: 68,
        destinations: [
          NavigationDestination(
            icon: const Icon(Symbols.dashboard_rounded),
            label: tr(context, 'nav_dashboard'),
          ),
          NavigationDestination(
            icon: const Icon(Symbols.dns_rounded),
            label: tr(context, 'nav_servers'),
          ),
          NavigationDestination(
            icon: const Icon(Symbols.tune_rounded),
            label: tr(context, 'nav_config'),
          ),
          NavigationDestination(
            icon: const Icon(Symbols.lan_rounded),
            label: tr(context, 'nav_network'),
          ),
          NavigationDestination(
            icon: const Icon(Symbols.settings_rounded),
            label: tr(context, 'nav_prefs'),
          ),
          NavigationDestination(
            icon: const Icon(Symbols.monitor_heart_rounded),
            label: tr(context, 'nav_diag'),
          ),
          NavigationDestination(
            icon: const Icon(Symbols.speed_rounded),
            label: tr(context, 'nav_speed'),
          ),
        ],
      ),
    );
  }
}
