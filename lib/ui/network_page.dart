import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../l10n/strings.dart';
import '../services/my_ip.dart';
import '../services/vpn_channel.dart';
import '../state/app_state.dart';
import 'theme.dart';

/// Network section: real connection status, exit and local IPs, the active server and the DNS mode.
/// Every value comes from [AppState]; nothing is filled in when the data isn't available.
class NetworkPage extends StatelessWidget {
  const NetworkPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) => Scaffold(
        appBar: AppBar(
          title: Text(tr(context, 'title_network')),
          actions: [
            IconButton(
              tooltip: tr(context, 'btn_refresh'),
              icon: state.loadingIps
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Symbols.refresh_rounded),
              onPressed: state.loadingIps ? null : () => state.refreshMyIps(),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _Card(
              icon: Symbols.shield_rounded,
              title: _statusLabel(context, state.status),
              children: [
                _Row(label: tr(context, 'lbl_mode'), value: state.proxyMode ? tr(context, 'lbl_proxy_mode') : tr(context, 'lbl_vpn_mode')),
                _Row(label: tr(context, 'lbl_active_server'), value: _serverName(context, state)),
                _Row(label: tr(context, 'lbl_dns_mode'), value: state.device.serverlessMode.toUpperCase()),
              ],
            ),
            const SizedBox(height: 12),
            _Card(
              icon: Symbols.public_rounded,
              title: tr(context, 'lbl_ip'),
              children: _ipRows(context, state.myIps, state.isConnected),
            ),
            const SizedBox(height: 12),
            _Card(
              icon: Symbols.router_rounded,
              title: tr(context, 'lbl_local_ip'),
              children: [
                _Row(label: tr(context, 'lbl_local_ip'), value: state.lanIp ?? tr(context, 'lbl_unknown')),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static String _statusLabel(BuildContext context, VpnStatus status) => switch (status) {
    VpnStatus.disconnected => tr(context, 'status_disconnected'),
    VpnStatus.connecting => tr(context, 'status_connecting'),
    VpnStatus.connected => tr(context, 'status_connected'),
    VpnStatus.disconnecting => tr(context, 'status_disconnecting'),
  };

  static String _serverName(BuildContext context, AppState state) {
    final sel = state.selected;
    if (sel == null) return tr(context, 'lbl_none');
    final d = sel.deployment;
    return d.name.isNotEmpty ? d.name : d.host;
  }

  static List<Widget> _ipRows(BuildContext context, MyIps? ips, bool connected) {
    if (ips == null) {
      return [_Row(label: tr(context, 'lbl_ip'), value: tr(context, 'lbl_unknown'))];
    }
    final rows = <Widget>[];
    if (connected && ips.cloudflare != null) {
      rows.add(_Row(label: 'Cloudflare', value: ips.cloudflare!.ip, ltr: true, sub: ips.cloudflare!.isp));
    }
    if (connected && ips.other != null) {
      rows.add(_Row(label: tr(context, 'lbl_ip'), value: ips.other!.ip, ltr: true, sub: ips.other!.isp));
    }
    if (!connected && ips.local != null) {
      rows.add(_Row(label: tr(context, 'lbl_ip'), value: ips.local!.ip, ltr: true, sub: ips.local!.isp));
    }
    if (rows.isEmpty) {
      rows.add(_Row(label: tr(context, 'lbl_ip'), value: tr(context, 'lbl_unknown')));
    }
    return rows;
  }
}

class _Card extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<Widget> children;
  const _Card({required this.icon, required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      elevation: 0,
      color: scheme.surfaceContainerHigh,
      shape: roundedShape(
        kCardRadius,
        side: BorderSide(color: scheme.outlineVariant, width: 0.8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: scheme.primary, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final String? sub;
  final bool ltr;
  const _Row({required this.label, required this.value, this.sub, this.ltr = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final valueWidget = Text(
      value,
      style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Technical values (IPs, DNS names) always read left-to-right.
                ltr
                    ? Directionality(textDirection: TextDirection.ltr, child: valueWidget)
                    : valueWidget,
                if (sub != null && sub!.isNotEmpty)
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      sub!,
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
