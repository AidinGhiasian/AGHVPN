import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../l10n/strings.dart';
import '../services/local_proxy.dart';
import '../state/app_state.dart';
import 'theme.dart';

/// Speed test: ping, download and upload, all measured for real.
///
/// Ping is the tunnel delay from the VPN core (needs an active connection).
/// Download and upload move real bytes to and from a public speed endpoint
/// (speed.cloudflare.com) and time them. When connected, the traffic goes through the
/// same local proxy the app uses for its own requests, so the result is for the tunnel.
/// Results are never estimated: a failed step shows an error instead of a number.
class SpeedTestPage extends StatefulWidget {
  const SpeedTestPage({super.key});

  @override
  State<SpeedTestPage> createState() => _SpeedTestPageState();
}

class _SpeedTestPageState extends State<SpeedTestPage> {
  static const _host = 'speed.cloudflare.com';
  static const _downloadBytes = 15 * 1000 * 1000;
  static const _uploadBytes = 5 * 1000 * 1000;
  static const _timeout = Duration(seconds: 60);

  bool _running = false;
  String _stage = '';
  double? _pingMs;
  double? _downMbps;
  double? _upMbps;
  String? _error;

  Future<void> _run(AppState state) async {
    // Prevent duplicate runs: a second tap while running does nothing.
    if (_running) return;
    setState(() {
      _running = true;
      _error = null;
      _pingMs = null;
      _downMbps = null;
      _upMbps = null;
      _stage = '';
    });

    try {
      if (state.isConnected) {
        await state.testPing();
        final ping = state.pingMs;
        if (ping != null && ping >= 0) _pingMs = ping.toDouble();
      }

      _setStage('down');
      _downMbps = await _measureDownload(state);

      _setStage('up');
      _upMbps = await _measureUpload(state);
    } catch (e) {
      _error = e is TimeoutException
          ? 'timeout'
          : e.toString().split('\n').first;
    } finally {
      if (mounted) {
        setState(() {
          _running = false;
          _stage = '';
        });
      }
    }
  }

  void _setStage(String stage) {
    if (mounted) setState(() => _stage = stage);
  }

  HttpClient _client(AppState state) {
    final client = HttpClient()..connectionTimeout = _timeout;
    // Same routing as the app's other requests: through the tunnel while connected.
    if (state.isConnected) LocalProxy.apply(client);
    return client;
  }

  Future<double> _measureDownload(AppState state) async {
    final client = _client(state);
    try {
      final uri = Uri.https(_host, '/__down', {'bytes': '$_downloadBytes'});
      final req = await client.getUrl(uri).timeout(_timeout);
      final res = await req.close().timeout(_timeout);
      if (res.statusCode != 200) {
        throw HttpException('HTTP ${res.statusCode}');
      }
      final watch = Stopwatch()..start();
      var received = 0;
      await for (final chunk in res.timeout(_timeout)) {
        received += chunk.length;
      }
      watch.stop();
      if (received == 0 || watch.elapsedMicroseconds == 0) {
        throw const HttpException('no data');
      }
      return _mbps(received, watch.elapsedMicroseconds);
    } finally {
      client.close(force: true);
    }
  }

  Future<double> _measureUpload(AppState state) async {
    final client = _client(state);
    try {
      final uri = Uri.https(_host, '/__up');
      final req = await client.postUrl(uri).timeout(_timeout);
      final body = Uint8List(_uploadBytes); // zero-filled payload of fixed size
      req.contentLength = body.length;
      final watch = Stopwatch()..start();
      req.add(body);
      final res = await req.close().timeout(_timeout);
      await res.drain<void>().timeout(_timeout);
      watch.stop();
      if (res.statusCode != 200) {
        throw HttpException('HTTP ${res.statusCode}');
      }
      return _mbps(body.length, watch.elapsedMicroseconds);
    } finally {
      client.close(force: true);
    }
  }

  static double _mbps(int bytes, int micros) => (bytes * 8) / (micros / 1e6) / 1e6;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'title_speed'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (!state.isConnected)
            _Note(text: tr(context, 'msg_not_connected'), color: scheme.onSurfaceVariant),
          _Note(text: tr(context, 'msg_speed_note'), color: scheme.onSurfaceVariant),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _Metric(
                  label: tr(context, 'lbl_ping'),
                  value: _pingMs == null ? '—' : _pingMs!.toStringAsFixed(0),
                  unit: 'ms',
                  active: _stage.isEmpty && _running,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Metric(
                  label: tr(context, 'lbl_download'),
                  value: _downMbps == null ? '—' : _downMbps!.toStringAsFixed(1),
                  unit: 'Mbps',
                  active: _stage == 'down',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Metric(
                  label: tr(context, 'lbl_upload'),
                  value: _upMbps == null ? '—' : _upMbps!.toStringAsFixed(1),
                  unit: 'Mbps',
                  active: _stage == 'up',
                ),
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 16),
            Card(
              elevation: 0,
              color: scheme.errorContainer,
              shape: roundedShape(kCardRadius),
              child: ListTile(
                leading: Icon(Symbols.error_rounded, color: scheme.onErrorContainer),
                title: Text(
                  tr(context, 'msg_speed_failed'),
                  style: TextStyle(color: scheme.onErrorContainer, fontWeight: FontWeight.w600),
                ),
                subtitle: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(_error!, style: TextStyle(color: scheme.onErrorContainer)),
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: _running ? null : () => _run(state),
              icon: _running
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Symbols.play_arrow_rounded),
              label: Text(
                _running
                    ? tr(context, 'msg_busy')
                    : (_downMbps == null && _upMbps == null
                          ? tr(context, 'btn_start_test')
                          : tr(context, 'btn_run_again')),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final bool active;
  const _Metric({
    required this.label,
    required this.value,
    required this.unit,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(kCardRadius),
        border: Border.all(
          color: active ? scheme.primary : scheme.outlineVariant,
          width: active ? 1.4 : 0.8,
        ),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
          ),
          const SizedBox(height: 8),
          // Numbers always read left-to-right.
          Directionality(
            textDirection: TextDirection.ltr,
            child: FittedBox(
              child: Text(
                value,
                style: TextStyle(
                  color: scheme.primary,
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          Text(unit, style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 12)),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  final String text;
  final Color color;
  const _Note({required this.text, required this.color});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(text, style: TextStyle(color: color, height: 1.5)),
  );
}
