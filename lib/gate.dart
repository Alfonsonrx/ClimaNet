import 'format.dart';

String gateText(bool? open) => open == null ? dash : (open ? 'ABIERTA' : 'CERRADA');

String angleText(int? a) => a == null ? dash : '$a°';

String actionLabel(bool? open, {bool long = false}) =>
    '> ${open == true ? 'CERRAR' : 'ABRIR'}${long ? ' COMPUERTA' : ''}';

String autoHint(int thr, {bool long = false}) =>
    long ? 'si (dist < ${thr}cm) abrir() si no cerrar()' : '// abre si dist < ${thr}cm';

const manualHint = '// control manual';

const noResponseText = '! sin respuesta';

String umbralScale(int thr) {
  final k = ((thr - 5) / 55 * 17).round();
  return '5├${[for (var i = 0; i < 18; i++) i == k ? '█' : '─'].join()}┤60';
}

const _post = '   │   │                         ║';
const _ground = '═══╧═══╧═════════════════════════╩═════';
const _big = {
  false: ['', '', '', '   ┌───┐', '   │ o ╞═══╬═════╬═════╬═════╬═══╗', _post, _post, _ground],
  true: ['     ║', '     ╬', '     ║', '   ┌─╫─┐', '   │ o │                         ╥', _post, _post, _ground],
};
const _small = {
  false: ['', ' ┌─┐', ' │o╞══╬═══╬═══╬═══╡', '─┴─┴────────────────'],
  true: ['  ║', ' ┌╫┐', ' │o│', '─┴─┴────────────────'],
};

/// The barrier in text, each line padded to 39 (20 when [small]); unknown draws closed.
List<String> gateArt(bool? open, {bool small = false}) =>
    [for (final l in (small ? _small : _big)[open == true]!) l.padRight(small ? 20 : 39)];
