import 'package:climanet/gate.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('004 FR-1.h gate state text: --, ABIERTA, CERRADA', () {
    expect(gateText(null), '--');
    expect(gateText(true), 'ABIERTA');
    expect(gateText(false), 'CERRADA');
  });

  test('004 FR-1.i angle text: <angle>° or --', () {
    expect(angleText(90), '90°');
    expect(angleText(0), '0°');
    expect(angleText(null), '--');
  });

  test('004 FR-2.j action label: ABRIR when not open, CERRAR when open, short and long', () {
    expect(actionLabel(false), '> ABRIR');
    expect(actionLabel(null), '> ABRIR');
    expect(actionLabel(true), '> CERRAR');
    expect(actionLabel(false, long: true), '> ABRIR COMPUERTA');
    expect(actionLabel(true, long: true), '> CERRAR COMPUERTA');
  });

  test('004 FR-2.k AUTO hint with the opening distance, short and long', () {
    expect(autoHint(25), '// abre si dist < 25cm');
    expect(autoHint(25, long: true), 'si (dist < 25cm) abrir() si no cerrar()');
  });

  test('004 FR-2.l MANUAL hint on the Panel', () {
    expect(manualHint, '// control manual');
  });

  test('004 FR-4.h scale: 5├ + 18 cells + ┤60, █ at round((d-5)/55*17)', () {
    String cells(int d) => umbralScale(d).substring(2, 20);
    expect(umbralScale(20), startsWith('5├'));
    expect(umbralScale(20), endsWith('┤60'));
    expect(umbralScale(20).length, 2 + 18 + 3);
    expect(cells(5).indexOf('█'), 0);
    expect(cells(20).indexOf('█'), 5);
    expect(cells(60).indexOf('█'), 17);
    expect('█'.allMatches(umbralScale(33)).length, 1);
    expect(cells(33).replaceAll('█', ''), '─' * 17);
  });

  test('004 FR-6.g big drawing: arm across while not open, upright while open', () {
    final closed = gateArt(false);
    final open = gateArt(true);
    expect(closed, hasLength(8));
    expect(open, hasLength(8));
    expect(closed[4], contains('╞═══╬'));
    expect(open[0], contains('║'));
    expect(open.any((l) => l.contains('╬═')), isFalse);
    expect(gateArt(null), closed);
    for (final l in [...closed, ...open]) {
      expect(l.length, 39, reason: l);
    }
    expect(closed.last, open.last);
  });

  test('004 FR-6.g small drawing for the Panel, 4 lines of 20', () {
    final closed = gateArt(false, small: true);
    final open = gateArt(true, small: true);
    expect(closed[2], ' │o╞══╬═══╬═══╬═══╡ ');
    expect(open[0].trimRight(), '  ║');
    expect(open[1].trimRight(), ' ┌╫┐');
    expect(open.any((l) => l.contains('╬')), isFalse);
    for (final l in [...closed, ...open]) {
      expect(l.length, 20, reason: l);
    }
  });
}
