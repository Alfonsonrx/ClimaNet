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
                  style: grotesk(26, letterSpacing: -0.52, color: C.ink),
                ),
                Text(
                  'El mismo broker que usa la estación',
                  style: inter(13, color: C.muted),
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
                        bg: on ? C.okSoft : C.neutralSoft,
                        fg: on ? C.primary : C.muted,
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
                              style: grotesk(19, color: C.ink),
                            ),
                            Text(
                              '${s.settings.broker}:${s.settings.port}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: inter(12, color: C.muted),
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
                          backgroundColor: on ? Colors.white : C.action,
                          foregroundColor: on ? C.ink : Colors.white,
                          disabledBackgroundColor: C.action.withValues(
                            alpha: .5,
                          ),
                          disabledForegroundColor: Colors.white,
                          side: BorderSide(color: on ? C.outlineBtn : C.action),
                          minimumSize: const Size(0, 40),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          tapTargetSize: MaterialTapTargetSize.padded,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          textStyle: inter(13, weight: FontWeight.w600),
                        ),
                        child: Text(on ? 'Desconectar' : 'Conectar'),
                      ),
                    ],
                  ),
                  if (!on && s.connError != null)
                    Text(s.connError!, style: inter(12, color: C.orange)),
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
                                Text(label, style: inter(11, color: C.muted)),
                                Text(value, style: grotesk(16, color: C.ink)),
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
                          style: mono(12.5, color: C.ink),
                        ),
                      ),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 120),
                        child: Text(
                          s.topicValue(t.name),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: grotesk(14, color: C.chipInk),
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
          style: inter(
            12,
            weight: FontWeight.w600,
            color: C.muted2,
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
                  const Divider(height: 1, thickness: 1, color: C.divider),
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
          style: inter(14, weight: FontWeight.w500, color: C.ink),
        ),
        Expanded(
          child: Semantics(
            label: label,
            child: TextField(
              controller: controller,
              keyboardType: type,
              textAlign: TextAlign.right,
              style: inter(14, color: C.ink),
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
                errorText: error,
                errorStyle: inter(12, color: C.orange),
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
        color: sub ? C.blueSoft : C.pubSoft,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        sub ? 'SUB' : 'PUB',
        style: inter(
          10,
          weight: FontWeight.w700,
          color: sub ? C.blueChip : C.pubInk,
        ).copyWith(letterSpacing: 0.4),
      ),
    );
  }
}
