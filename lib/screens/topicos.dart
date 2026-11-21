import 'package:flutter/material.dart';

import '../layout.dart';
import '../store.dart';
import '../theme.dart';
import '../topics.dart';
import '../widgets.dart';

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
    for (final k in TopicKey.values)
      k: TextEditingController(text: edited.suffixes[k]),
  };
  String? saved;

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
    saved = null;
  });

  void reset() {
    prefix.text = TopicSet.defaults.prefix;
    for (final k in TopicKey.values) {
      suffix[k]!.text = k.defaultSuffix;
    }
    edit(TopicSet.defaults);
  }

  void save() {
    widget.store.applyTopics(edited);
    setState(
      () => saved =
          'OK guardado · resub ${widget.store.subscribedNames.length} tópicos',
    );
  }

  Widget _rows(TopicDir dir, TopicSet base, Map<TopicKey, Problem> bad) =>
      Column(
        children: [
          for (final k in TopicKey.values.where((k) => k.group == dir))
            _FieldRow(
              fieldKey: ValueKey('field-${k.key}'),
              label: k.key,
              controller: suffix[k]!,
              prefixText: edited.prefix,
              invalid: bad[k] != null,
              changed: edited.full(k) != base.full(k),
              onChanged: (v) => edit(edited.withSuffix(k, v)),
            ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final base = widget.store.topicSet;
    final p = problems(edited);
    final lines = diffLines(base, edited);
    final canSave = p.prefix == null && p.topics.isEmpty && lines.isNotEmpty;
    final status = saved ?? statusLine(base, edited);
    final statusColor = saved != null
        ? C.green
        : switch (status[0]) {
            '!' => C.red,
            '~' => C.amber,
            _ => C.muted,
          };
    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        child: Column(
          children: [
            _Header(),
            Expanded(
              child: ScreenBody(
                maxWidth: 720, // 009 FR-3.f: one column from medium up
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    const TitleBlock(
                      comment: 'edita si tu firmware usa otros tópicos',
                      title: 'TOPICS.CONF',
                    ),
                    TermBox(
                      legend: '[PREFIX]',
                      padding: const EdgeInsets.fromLTRB(12, 16, 12, 10),
                      child: _FieldRow(
                        fieldKey: const ValueKey('field-prefix'),
                        label: 'prefix',
                        controller: prefix,
                        invalid: p.prefix != null,
                        changed: edited.prefix != base.prefix,
                        onChanged: (v) => edit(edited.withPrefix(v)),
                      ),
                    ),
                    TermBox(
                      legend: '[SUB] ← estación',
                      legendColor: C.cyan,
                      padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
                      child: _rows(TopicDir.sub, base, p.topics),
                    ),
                    TermBox(
                      legend: '[PUB] → app',
                      legendColor: C.amber,
                      padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
                      child: _rows(TopicDir.pub, base, p.topics),
                    ),
                    TermBox(
                      legend: '[DIFF]',
                      legendColor: C.muted,
                      fill: C.panel,
                      padding: const EdgeInsets.fromLTRB(12, 14, 12, 8),
                      child: Column(
                        children: [
                          for (final (sign, text) in lines.isEmpty
                              ? [('#', 'sin cambios respecto al guardado')]
                              : lines)
                            _DiffRow(sign, text),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: C.border)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      status,
                      style: mono(11, weight: FontWeight.w700, color: statusColor),
                    ),
                  ),
                  Row(
                    spacing: 8,
                    children: [
                      Expanded(
                        child: TermButton(
                          label: '[ RESET ]',
                          color: C.border2,
                          onPressed: reset,
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: TermButton(
                          label: '[ :w GUARDAR ]',
                          filled: true,
                          onPressed: canSave ? save : null,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    height: 44,
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: C.border)),
    ),
    child: Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'climanet',
                    style: mono(12, weight: FontWeight.w700, color: C.green),
                  ),
                  TextSpan(text: '@arica:~/mqtt\$', style: mono(12, color: C.muted)),
                ],
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        Semantics(
          button: true,
          label: '← MQTT',
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(context).maybePop(),
            child: Container(
              height: 44,
              constraints: const BoxConstraints(minWidth: 44),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                border: Border(left: BorderSide(color: C.border)),
              ),
              child: Text(
                '← MQTT',
                style: mono(12, weight: FontWeight.w700, color: C.green),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _FieldRow extends StatelessWidget {
  const _FieldRow({
    required this.fieldKey,
    required this.label,
    required this.controller,
    required this.invalid,
    required this.changed,
    required this.onChanged,
    this.prefixText,
  });
  final Key fieldKey;
  final String label;
  final TextEditingController controller;
  final bool invalid;
  final bool changed;
  final ValueChanged<String> onChanged;
  final String? prefixText;

  static const _ch = 12 * 0.6;

  static OutlineInputBorder _border(Color c) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(2),
    borderSide: BorderSide(color: c),
  );

  @override
  Widget build(BuildContext context) {
    final accent = invalid ? C.red : (changed ? C.amber : null);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Row(
        spacing: 6,
        children: [
          SizedBox(
            width: _ch,
            child: Text(
              invalid ? '!' : (changed ? '~' : ' '),
              softWrap: false,
              style: mono(12, weight: FontWeight.w700, color: invalid ? C.red : C.amber),
            ),
          ),
          SizedBox(
            width: 7 * _ch,
            child: Text(label, style: mono(12, color: C.muted)),
          ),
          Expanded(
            child: Semantics(
              label: label,
              child: TextField(
                key: fieldKey,
                controller: controller,
                onChanged: onChanged,
                style: mono(12),
                cursorColor: C.green,
                decoration: InputDecoration(
                  isDense: true,
                  filled: true,
                  fillColor: C.panel,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
                  prefixText: prefixText,
                  prefixStyle: mono(12, color: C.muted),
                  border: _border(accent ?? C.border),
                  enabledBorder: _border(accent ?? C.border),
                  focusedBorder: _border(accent ?? C.green),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DiffRow extends StatelessWidget {
  const _DiffRow(this.sign, this.text);
  final String sign;
  final String text;

  @override
  Widget build(BuildContext context) {
    final color = switch (sign) {
      '-' => C.red,
      '+' => C.green,
      _ => C.muted,
    };
    final style = mono(11.5, color: color, height: 1.45);
    return Row(
      spacing: 8,
      children: [
        SizedBox(
          width: 11.5 * 0.6,
          child: Text(
            sign,
            softWrap: false,
            style: style.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        Expanded(
          child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: style),
        ),
      ],
    );
  }
}
