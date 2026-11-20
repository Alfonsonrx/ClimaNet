import 'package:flutter/material.dart';

import '../format.dart';
import '../persist.dart';
import '../store.dart';
import '../topics.dart' show TopicKeyInfo;
import 'theme.dart';
import 'topicos.dart';
import 'widgets.dart';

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
  late final TextEditingController path;
  late Transport transport;
  String? brokerError;
  String? portError;
  String? pathError;
  String? transportError;

  @override
  void initState() {
    super.initState();
    final s = widget.store.settings;
    broker = TextEditingController(text: s.broker);
    port = TextEditingController(text: '${s.port}');
    clientId = TextEditingController(text: s.clientId);
    path = TextEditingController(text: s.path);
    transport = s.transport;
  }

  @override
  void dispose() {
    broker.dispose();
    port.dispose();
    clientId.dispose();
    path.dispose();
    super.dispose();
  }

  void connect() {
    final r = widget.store.connectWith(broker.text, port.text, clientId.text, transport: transport, path: path.text);
    setState(() {
      brokerError = r.brokerError;
      portError = r.portError;
      pathError = r.pathError;
      transportError = r.transportError;
    });
  }

  // 008 FR-2.e: a known broker's port for the picked transport; any other broker keeps its port.
  void pick(Transport t) => setState(() {
    transport = t;
    final p = portFor(broker.text, t);
    if (p != null) port.text = '$p';
  });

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
          on ? (s.latencyMs == null ? oDash : '${s.latencyMs} ms') : oDash,
        ),
        ('Mensajes', on ? thousands(s.msgCount) : oDash),
        ('Desde', on ? hhmm(s.connectedAt!) : oDash),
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
                  style: grotesk(26, letterSpacing: -0.52, color: O.ink),
                ),
                Text(
                  'El mismo broker que usa la estación',
                  style: inter(13, color: O.muted),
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
                        bg: on ? O.okSoft : O.neutralSoft,
                        fg: on ? O.primary : O.muted,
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
                              style: grotesk(19, color: O.ink),
                            ),
                            Text(
                              '${s.settings.broker}:${s.settings.port}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: inter(12, color: O.muted),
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
                          backgroundColor: on ? Colors.white : O.action,
                          foregroundColor: on ? O.ink : Colors.white,
                          disabledBackgroundColor: O.action.withValues(
                            alpha: .5,
                          ),
                          disabledForegroundColor: Colors.white,
                          side: BorderSide(color: on ? O.outlineBtn : O.action),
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
                    Text(s.connError!, style: inter(12, color: O.orange)),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: O.bg,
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
                                Text(label, style: inter(11, color: O.muted)),
                                Text(value, style: grotesk(16, color: O.ink)),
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
              // 008 FR-2.k, spec D10: Broker, Transporte, Puerto, Ruta, Client ID.
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Row(
                      spacing: 12,
                      children: [
                        Text('Transporte', style: inter(14, weight: FontWeight.w500, color: O.ink)),
                        Expanded(
                          child: PillSegmented<Transport>(
                            options: [
                              if (!s.web) (Transport.tcp, 'TCP'),
                              (Transport.ws, 'WS'),
                              (Transport.wss, 'WSS'),
                            ],
                            selected: transport,
                            onChanged: pick,
                          ),
                        ),
                      ],
                    ),
                    if (transportError != null) Text(transportError!, style: inter(12, color: O.orange)),
                  ],
                ),
              ),
              _FieldRow(
                'Puerto',
                port,
                error: portError,
                type: TextInputType.number,
              ),
              if (transport != Transport.tcp) _FieldRow('Ruta', path, error: pathError),
              _FieldRow('Client ID', clientId),
            ]),
            _Section('TÓPICOS', trailing: _EditLink(store: s), [
              for (final t in s.topics)
                SizedBox(
                  height: 44,
                  child: Row(
                    spacing: 10,
                    children: [
                      _Chip(t.key?.group ?? t.dir), // umbral is subscribed but listed with the published (006 FR-1.a)
                      Expanded(
                        child: Text(
                          s.nameOf(t),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: mono(12.5, color: O.ink),
                        ),
                      ),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 120),
                        child: Text(
                          s.topicValue(s.nameOf(t)) ?? oDash,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: grotesk(14, color: O.chipInk),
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
  const _Section(this.title, this.rows, {this.trailing});
  final String title;
  final List<Widget> rows;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 6,
    children: [
      Padding(
        padding: const EdgeInsets.only(left: 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: inter(
                  12,
                  weight: FontWeight.w600,
                  color: O.muted2,
                ).copyWith(letterSpacing: 0.72),
              ),
            ),
            ?trailing,
          ],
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
                  const Divider(height: 1, thickness: 1, color: O.divider),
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
          style: inter(14, weight: FontWeight.w500, color: O.ink),
        ),
        Expanded(
          child: Semantics(
            label: label,
            child: TextField(
              controller: controller,
              keyboardType: type,
              textAlign: TextAlign.right,
              style: inter(14, color: O.ink),
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
                errorText: error,
                errorStyle: inter(12, color: O.orange),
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
        color: sub ? O.blueSoft : O.pubSoft,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        sub ? 'SUB' : 'PUB',
        style: inter(
          10,
          weight: FontWeight.w700,
          color: sub ? O.blueChip : O.pubInk,
        ).copyWith(letterSpacing: 0.4),
      ),
    );
  }
}

/// 007 FR-3.a: "Editar" right of the TÓPICOS header, opening the original editor (FR-3.b).
class _EditLink extends StatelessWidget {
  const _EditLink({required this.store});
  final ClimaStore store;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Editar',
    excludeSemantics: true,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => TopicosScreen(store: store)),
      ),
      child: Container(
        height: 44,
        constraints: const BoxConstraints(minWidth: 44),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            const Icon(Icons.edit_outlined, size: 14, color: O.primary),
            Text('Editar', style: inter(13, weight: FontWeight.w600, color: O.primary)),
          ],
        ),
      ),
    ),
  );
}
