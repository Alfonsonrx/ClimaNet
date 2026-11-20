import 'package:flutter/material.dart';

import 'store.dart';
import 'theme.dart';
import 'widgets.dart';

class TopBar extends StatelessWidget {
  const TopBar({super.key, required this.store, required this.index, required this.goTo});
  final ClimaStore store;
  final int index;
  final ValueChanged<int> goTo;

  static const _paths = ['~\$', '~/historial\$', '~/compuerta\$', '~/mqtt\$'];

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final online = store.conn == ConnState.connected;
          final color = online ? C.green : C.red;
          final label = online ? 'EN LÍNEA' : 'SIN CONEXIÓN';
          return Container(
            height: 44,
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: C.border))),
            child: Row(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16),
                    child: Text.rich(
                      TextSpan(children: [
                        TextSpan(text: 'climanet', style: mono(12, weight: FontWeight.w700, color: C.green)),
                        TextSpan(text: '@arica:', style: mono(12)),
                        TextSpan(text: _paths[index], style: mono(12, color: C.muted)),
                      ]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                Semantics(
                  button: true,
                  label: label,
                  excludeSemantics: true,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => goTo(3),
                    child: Container(
                      height: 44,
                      constraints: const BoxConstraints(minWidth: 44),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(border: Border(left: BorderSide(color: C.border))),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ExcludeSemantics(
                            child: Blink(
                              period: const Duration(milliseconds: 1600),
                              child: Text('●', style: mono(12, color: color)),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(label, style: mono(12, weight: FontWeight.w700, color: color)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
}
