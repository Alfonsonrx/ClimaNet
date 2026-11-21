import 'package:flutter/material.dart';

import '../format.dart';
import '../layout.dart';
import '../persist.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';
import 'topicos.dart';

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

  // 009 FR-5.b–c: Enter connects as the button does, only while disconnected.
  void submit() {
    if (widget.store.conn == ConnState.disconnected) connect();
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
      final (status, statusColor) = on
          ? ('● CONECTADO', C.green)
          : connecting
          ? ('◌ CONECTANDO…', C.muted)
          : ('● DESCONECTADO', C.red);
      final lines = sizeClass(context) == SizeClass.expanded ? 20 : 10; // 009 FR-4.d
      return ScreenBody(
        child: TwoColumns(
          top: const [
            TitleBlock(
              comment: 'mismo broker que la estación',
              title: 'CONEXIÓN_MQTT',
            ),
          ],
          left: [
            TermBox(
              legend: '[ESTADO]',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  Row(
                    spacing: 10,
                    children: [
                      Expanded(
                        child: Text(
                          status,
                          style: mono(
                            20,
                            weight: FontWeight.w700,
                            color: statusColor,
                          ),
                        ),
                      ),
                      if (on)
                        TermButton(
                          label: '[ DESCONECTAR ]',
                          color: C.border2,
                          onPressed: s.disconnectNow,
                        )
                      else
                        TermButton(
                          label: '[ CONECTAR ]',
                          filled: true,
                          onPressed: connecting ? null : connect,
                        ),
                    ],
                  ),
                  if (!on && s.connError != null)
                    Text(s.connError!, style: mono(11, color: C.red)),
                  const SizedBox(
                    height: 1,
                    child: CustomPaint(painter: _Dashed()),
                  ),
                  Row(
                    children: [
                      _Stat(
                        'lat',
                        on
                            ? (s.latencyMs == null ? dash : '${s.latencyMs}ms')
                            : dash,
                      ),
                      _Stat('rx', on ? thousands(s.msgCount) : dash),
                      _Stat(
                        'desde',
                        on ? hhmm(s.connectedAt!) : dash,
                        align: TextAlign.right,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            TermBox(
              legend: '[CONFIG]',
              child: Column(
                spacing: 8,
                children: [
                  _Field('broker', broker, submit, error: brokerError),
                  _Row(
                    'transporte',
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        Segmented<Transport>(
                          options: [
                            if (!s.web) (Transport.tcp, 'TCP'),
                            (Transport.ws, 'WS'),
                            (Transport.wss, 'WSS'),
                          ],
                          selected: transport,
                          onChanged: pick,
                        ),
                        if (transportError != null)
                          Text(transportError!, style: mono(11, color: C.red)),
                      ],
                    ),
                  ),
                  _Field(
                    'puerto',
                    port,
                    submit,
                    error: portError,
                    type: TextInputType.number,
                  ),
                  if (transport != Transport.tcp)
                    _Field('ruta', path, submit, error: pathError),
                  _Field('client_id', clientId, submit),
                  _TopicsRow(store: widget.store),
                ],
              ),
            ),
          ],
          right: [
            TermBox(
              legend: '[TERMINAL]',
              legendColor: C.muted,
              fill: C.panel,
              padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 3,
                children: [
                  for (final l in s.log.skip(
                    s.log.length > lines ? s.log.length - lines : 0,
                  ))
                    _LogRow(l),
                  _TermRow(
                    '\$',
                    C.green,
                    ExcludeSemantics(
                      child: Blink(
                        child: Text('█', style: mono(11.5, color: C.green)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _Dashed extends CustomPainter {
  const _Dashed();

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = C.border;
    for (var x = 0.0; x < size.width; x += 8) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 4, 1), p);
    }
  }

  @override
  bool shouldRepaint(_Dashed old) => false;
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value, {this.align = TextAlign.start});
  final String label;
  final String value;
  final TextAlign align;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Text.rich(
      TextSpan(
        text: '$label ',
        children: [
          TextSpan(
            text: value,
            style: const TextStyle(color: C.text),
          ),
        ],
      ),
      textAlign: align,
      style: mono(11, color: C.muted),
    ),
  );
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.child);
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 76,
        height: 44,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(label, style: mono(12, color: C.muted)),
        ),
      ),
      Expanded(child: child),
    ],
  );
}

class _Field extends StatelessWidget {
  const _Field(this.label, this.controller, this.onSubmit, {this.error, this.type});
  final String label;
  final TextEditingController controller;
  final VoidCallback onSubmit; // Enter (009 FR-5.b–c)
  final String? error;
  final TextInputType? type;

  static OutlineInputBorder _border(Color c) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(2),
    borderSide: BorderSide(color: c),
  );

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 76,
        height: 44,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(label, style: mono(12, color: C.muted)),
        ),
      ),
      Expanded(
        child: Semantics(
          label: label,
          child: TextField(
            controller: controller,
            onSubmitted: (_) => onSubmit(),
            keyboardType: type,
            style: mono(13),
            cursorColor: C.green,
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: C.panel,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 13,
              ),
              border: _border(C.border),
              enabledBorder: _border(C.border),
              focusedBorder: _border(C.green),
              errorText: error,
              errorStyle: mono(11, color: C.red),
            ),
          ),
        ),
      ),
    ],
  );
}

class _TopicsRow extends StatelessWidget {
  const _TopicsRow({required this.store});
  final ClimaStore store;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 76,
        height: 44,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text('topics', style: mono(12, color: C.muted)),
        ),
      ),
      Expanded(
        child: Semantics(
          button: true,
          label: 'Editar tópicos',
          excludeSemantics: true,
          child: ClickDetector( // 009 FR-5.a
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => TopicosScreen(store: store)),
            ),
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: C.panel,
                border: Border.all(color: C.border2),
                borderRadius: BorderRadius.circular(2),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      '${store.topicSet.prefix}* · ${TopicKey.values.length}',
                      overflow: TextOverflow.ellipsis,
                      style: mono(13),
                    ),
                  ),
                  Text(
                    '[EDIT]',
                    style: mono(13, weight: FontWeight.w700, color: C.green),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

class _TermRow extends StatelessWidget {
  const _TermRow(this.prefix, this.prefixColor, this.child);
  final String prefix;
  final Color prefixColor;
  final Widget child;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      SizedBox(
        width: 3 * 11.5 * 0.6,
        child: Text(
          prefix,
          maxLines: 1,
          softWrap: false,
          style: mono(
            11.5,
            weight: FontWeight.w700,
            color: prefixColor,
            height: 1.45,
          ),
        ),
      ),
      Expanded(child: child),
    ],
  );
}

class _LogRow extends StatelessWidget {
  const _LogRow(this.l);
  final LogLine l;

  @override
  Widget build(BuildContext context) {
    final (prefix, color) = switch (l.kind) {
      LogKind.cmd => ('\$', C.green),
      LogKind.ok => ('OK', C.green),
      LogKind.rx => ('←', C.green),
      LogKind.tx => ('→', C.cyan),
      LogKind.err => ('--', C.red),
    };
    final textColor = switch (l.kind) {
      LogKind.ok => C.muted,
      LogKind.err => C.red,
      _ => C.text,
    };
    return _TermRow(
      prefix,
      color,
      Row(
        spacing: 8,
        children: [
          Expanded(
            child: Text(
              l.text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: mono(11.5, color: textColor, height: 1.45),
            ),
          ),
          if (l.value.isNotEmpty)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 120),
              child: Text(
                l.value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: mono(
                  11.5,
                  weight: FontWeight.w700,
                  color: C.amber,
                  height: 1.45,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
