import 'package:flutter/material.dart';

import '../format.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

class ConexionScreen extends StatefulWidget {
  const ConexionScreen({super.key, required this.store});
  final ClimaStore store;

  @override
  State<ConexionScreen> createState() => _ConexionScreenState();
}

class _ConexionScreenState extends State<ConexionScreen> {
  late final TextEditingController broker;
  late final TextEditingController port;
  late final TextEditingController clientId;
  String? brokerError;
  String? portError;

  @override
  void initState() {
    super.initState();
    final s = widget.store.settings;
    broker = TextEditingController(text: s.broker);
    port = TextEditingController(text: '${s.port}');
    clientId = TextEditingController(text: s.clientId);
  }

  @override
  void dispose() {
    broker.dispose();
    port.dispose();
    clientId.dispose();
    super.dispose();
  }

  void connect() {
    final r = widget.store.connectWith(broker.text, port.text, clientId.text);
    setState(() {
      brokerError = r.brokerError;
      portError = r.portError;
    });
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.store,
    builder: (context, _) {
      final s = widget.store;
      final on = s.conn == ConnState.connected;
      final connecting = s.conn == ConnState.connecting;
      final stats = [
        (
          'Latencia',
          on ? (s.latencyMs == null ? dash : '${s.latencyMs} ms') : dash,
        ),
        ('Mensajes', on ? thousands(s.msgCount) : dash),
        ('Desde', on ? hhmm(s.connectedAt!) : dash),
      ];
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  'Conexión MQTT',
                  style: mono(26, letterSpacing: -0.52, color: C.text),
                ),
                Text(
                  'El mismo broker que usa la estación',
                  style: mono(13, color: C.muted),
                ),
              ],
            ),
            AppCard(
              radius: 22,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 14,
                children: [
                  Row(
                    spacing: 12,
                    children: [
                      IconTile(
                        icon: const Icon(Icons.wifi),
                        bg: on ? C.navActive : C.panel,
                        fg: on ? C.green : C.muted,
                        size: 44,
                        radius: 14,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              on
                                  ? 'Conectado'
                                  : connecting
                                  ? 'Conectando…'
                                  : 'Desconectado',
                              style: mono(19, color: C.text),
                            ),
                            Text(
                              '${s.settings.broker}:${s.settings.port}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: mono(12, color: C.muted),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: on
                            ? s.disconnectNow
                            : connecting
                            ? null
                            : connect,
                        style: TextButton.styleFrom(
                          backgroundColor: on ? C.panel : C.green,
                          foregroundColor: on ? C.text : C.bg,
                          disabledBackgroundColor: C.green.withValues(
                            alpha: .5,
                          ),
                          disabledForegroundColor: C.bg,
                          side: BorderSide(color: on ? C.border2 : C.green),
                          minimumSize: const Size(0, 40),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          tapTargetSize: MaterialTapTargetSize.padded,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: mono(13, weight: FontWeight.w600),
                        ),
                        child: Text(on ? 'Desconectar' : 'Conectar'),
                      ),
                    ],
                  ),
                  if (!on && s.connError != null)
                    Text(s.connError!, style: mono(12, color: C.red)),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: C.bg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      spacing: 8,
                      children: [
                        for (final (label, value) in stats)
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(label, style: mono(11, color: C.muted)),
                                Text(value, style: mono(16, color: C.text)),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            _Section('SERVIDOR', [
              _FieldRow('Broker', broker, error: brokerError),
              _FieldRow(
                'Puerto',
                port,
                error: portError,
                type: TextInputType.number,
              ),
              _FieldRow('Client ID', clientId),
            ]),
            _Section('TÓPICOS', [
              for (final t in s.topics)
                SizedBox(
                  height: 44,
                  child: Row(
                    spacing: 10,
                    children: [
                      _Chip(t.dir),
                      Expanded(
                        child: Text(
                          t.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: mono(12.5, color: C.text),
                        ),
                      ),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 120),
                        child: Text(
                          s.topicValue(t.name),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: mono(14, color: C.text),
                        ),
                      ),
                    ],
                  ),
                ),
            ]),
          ],
        ),
      );
    },
  );
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.rows);
  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 6,
    children: [
      Padding(
        padding: const EdgeInsets.only(left: 4),
        child: Text(
          title,
          style: mono(
            12,
            weight: FontWeight.w600,
            color: C.muted,
          ).copyWith(letterSpacing: 0.72),
        ),
      ),
      if (rows.isNotEmpty)
        AppCard(
          radius: 18,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0)
                  const Divider(height: 1, thickness: 1, color: C.border),
                rows[i],
              ],
            ],
          ),
        ),
    ],
  );
}

class _FieldRow extends StatelessWidget {
  const _FieldRow(this.label, this.controller, {this.error, this.type});
  final String label;
  final TextEditingController controller;
  final String? error;
  final TextInputType? type;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 50),
    child: Row(
      spacing: 12,
      children: [
        Text(
          label,
          style: mono(14, weight: FontWeight.w500, color: C.text),
        ),
        Expanded(
          child: Semantics(
            label: label,
            child: TextField(
              controller: controller,
              keyboardType: type,
              textAlign: TextAlign.right,
              style: mono(14, color: C.text),
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
                errorText: error,
                errorStyle: mono(12, color: C.red),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _Chip extends StatelessWidget {
  const _Chip(this.dir);
  final TopicDir dir;

  @override
  Widget build(BuildContext context) {
    final sub = dir == TopicDir.sub;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: sub ? C.panel : C.panel,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        sub ? 'SUB' : 'PUB',
        style: mono(
          10,
          weight: FontWeight.w700,
          color: sub ? C.cyan : C.amber,
        ).copyWith(letterSpacing: 0.4),
      ),
    );
  }
}
