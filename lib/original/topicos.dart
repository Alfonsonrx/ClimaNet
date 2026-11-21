import 'package:flutter/material.dart';

import '../layout.dart';
import '../store.dart';
import '../topics.dart';
import 'theme.dart';
import 'widgets.dart';

const _red = Color(0xFFC0392B);
const _green = Color(0xFF2E9E3A);
const _statusRed = Color(0xFFB03123);
const _statusAmber = Color(0xFF8A5A00);
const _disabled = Color(0xFF7E9C86);

const _labels = {
  TopicKey.temp: 'Temperatura',
  TopicKey.hum: 'Humedad',
  TopicKey.dist: 'Distancia',
  TopicKey.estado: 'Estado',
  TopicKey.angulo: 'Ángulo',
  TopicKey.modo: 'Modo',
  TopicKey.set: 'Comando',
  TopicKey.umbral: 'Umbral',
};

/// 007 FR-3: the original look of the 006 editor; rules from `topics.dart` (plan D6).
class TopicosScreen extends StatefulWidget {
  const TopicosScreen({super.key, required this.store});
  final ClimaStore store;

  @override
  State<TopicosScreen> createState() => _TopicosScreenState();
}

class _TopicosScreenState extends State<TopicosScreen> {
  late TopicSet edited = widget.store.topicSet;
  late final prefix = TextEditingController(text: edited.prefix);
  late final suffix = {
    for (final k in TopicKey.values) k: TextEditingController(text: edited.suffixes[k]),
  };
  (String, Color)? note; // "Guardado …" or "… restaurados", until the next edit

  @override
  void dispose() {
    prefix.dispose();
    for (final c in suffix.values) {
      c.dispose();
    }
    super.dispose();
  }

  void edit(TopicSet s) => setState(() {
        edited = s;
        note = null;
      });

  void reset() {
    prefix.text = TopicSet.defaults.prefix;
    for (final k in TopicKey.values) {
      suffix[k]!.text = k.defaultSuffix;
    }
    edit(TopicSet.defaults);
    setState(() => note = ('Tópicos predeterminados restaurados (sin guardar)', O.muted));
  }

  void save() {
    widget.store.applyTopics(edited);
    setState(() => note = ('Guardado · suscrito a ${widget.store.subscribedNames.length} tópicos', O.primary));
  }

  (String, Color) status(TopicSet base, ({Problem? prefix, Map<TopicKey, Problem> topics}) p) {
    if (p.prefix != null || p.topics.containsValue(Problem.invalid)) {
      return ('Revisa los tópicos en rojo: sin espacios, sin # ni +.', _statusRed);
    }
    if (p.topics.isNotEmpty) return ('Revisa los tópicos en rojo: hay tópicos repetidos.', _statusRed);
    final n = diff(base, edited).length;
    if (n == 0) return ('Sin cambios respecto a lo guardado', O.muted);
    return ('$n ${n == 1 ? 'cambio' : 'cambios'} sin guardar', _statusAmber);
  }

  Widget _group(String chip, String title, TopicDir dir, TopicSet base, Map<TopicKey, Problem> bad) {
    final keys = TopicKey.values.where((k) => k.group == dir).toList();
    final sub = dir == TopicDir.sub;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Row(spacing: 8, children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(color: sub ? O.blueSoft : O.pubSoft, borderRadius: BorderRadius.circular(6)),
              child: Text(chip,
                  style: inter(10, weight: FontWeight.w700, color: sub ? O.blueChip : O.pubInk).copyWith(letterSpacing: 0.4)),
            ),
            Text(title, style: inter(12, weight: FontWeight.w600, color: O.muted2).copyWith(letterSpacing: 0.72)),
          ]),
        ),
        AppCard(
          radius: 18,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(children: [
            for (final (i, k) in keys.indexed) ...[
              if (i > 0) const Divider(height: 1, thickness: 1, color: O.divider),
              SizedBox(
                height: 52,
                child: Row(children: [
                  SizedBox(width: 92, child: Text(_labels[k]!, style: inter(13, weight: FontWeight.w500, color: O.ink))),
                  Expanded(
                    child: _Field(
                      fieldKey: ValueKey('field-${k.key}'),
                      label: _labels[k]!,
                      controller: suffix[k]!,
                      height: 44, // artboard 34; 44 for 001 FR-3.c
                      radius: 8,
                      prefixText: edited.prefix,
                      border: _border(bad[k] != null, edited.full(k) != base.full(k)),
                      onChanged: (v) => edit(edited.withSuffix(k, v)),
                    ),
                  ),
                ]),
              ),
            ],
          ]),
        ),
      ],
    );
  }

  static Color _border(bool invalid, bool changed) => invalid ? _red : (changed ? _green : O.border);

  @override
  Widget build(BuildContext context) {
    final base = widget.store.topicSet;
    final p = problems(edited);
    final canSave = p.prefix == null && p.topics.isEmpty && diff(base, edited).isNotEmpty;
    final (text, color) = note ?? status(base, p);
    return Scaffold(
      backgroundColor: O.bg,
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: ScreenBody(
              maxWidth: 720, // 010 FR-3.f: one column from medium up
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Semantics(
                      button: true,
                      label: '‹ Conexión',
                      excludeSemantics: true,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => Navigator.of(context).maybePop(),
                        child: Container(
                          height: 44,
                          constraints: const BoxConstraints(minWidth: 44),
                          alignment: Alignment.centerLeft,
                          child: Text('‹ Conexión', style: inter(14, weight: FontWeight.w600, color: O.primary)),
                        ),
                      ),
                    ),
                  ),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: 2, children: [
                    Text('Tópicos MQTT', style: grotesk(26, letterSpacing: -0.52, color: O.ink)),
                    Text('Cámbialos si tu estación publica en otros tópicos', style: inter(13, color: O.muted)),
                  ]),
                  AppCard(
                    radius: 18,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 8, children: [
                      Text('Prefijo base', style: inter(13, weight: FontWeight.w600, color: O.ink)),
                      _Field(
                        fieldKey: const ValueKey('field-prefix'),
                        label: 'Prefijo base',
                        controller: prefix,
                        height: 44, // artboard 40; 44 for 001 FR-3.c
                        radius: 10,
                        border: _border(p.prefix != null, edited.prefix != base.prefix),
                        onChanged: (v) => edit(edited.withPrefix(v)),
                      ),
                      Text('Se antepone a todos los tópicos de abajo.', style: inter(12, color: O.muted)),
                    ]),
                  ),
                  _group('SUB', 'LA ESTACIÓN PUBLICA', TopicDir.sub, base, p.topics),
                  _group('PUB', 'LA APP PUBLICA', TopicDir.pub, base, p.topics),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: O.border)),
            ),
            // 010 FR-3.g: the white band spans the window; its content lines up with the column (plan D5).
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: sizeClass(context) == SizeClass.compact ? double.infinity : 720),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 10, children: [
                  Semantics(liveRegion: true, child: Text(text, style: inter(12, weight: FontWeight.w500, color: color))),
                  Row(spacing: 10, children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: reset,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          backgroundColor: Colors.white,
                          foregroundColor: O.ink,
                          side: const BorderSide(color: O.outlineBtn),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          textStyle: inter(14, weight: FontWeight.w600),
                        ),
                        child: const Text('Restaurar'),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        onPressed: canSave ? save : null,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(0, 48),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          backgroundColor: O.action,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: _disabled,
                          disabledForegroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          textStyle: inter(14, weight: FontWeight.w600),
                        ),
                        child: const Text('Guardar y resuscribir'),
                      ),
                    ),
                  ]),
                ]),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.fieldKey,
    required this.label,
    required this.controller,
    required this.height,
    required this.radius,
    required this.border,
    required this.onChanged,
    this.prefixText,
  });
  final Key fieldKey;
  final String label;
  final TextEditingController controller;
  final double height;
  final double radius;
  final Color border;
  final ValueChanged<String> onChanged;
  final String? prefixText;

  @override
  Widget build(BuildContext context) {
    final side = OutlineInputBorder(borderRadius: BorderRadius.circular(radius), borderSide: BorderSide(color: border));
    return SizedBox(
      height: height,
      child: Semantics(
        label: label,
        child: TextField(
          key: fieldKey,
          controller: controller,
          onChanged: onChanged,
          style: mono(12.5, color: O.ink),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: O.bg,
            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            prefixText: prefixText,
            prefixStyle: mono(12, color: O.muted),
            border: side,
            enabledBorder: side,
            focusedBorder: side,
          ),
        ),
      ),
    );
  }
}
