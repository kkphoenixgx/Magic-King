import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Contrato explícito do driver E2E para interações determinísticas com o app.
///
/// Isola detalhes do `WidgetTester` (frames, animações infinitas, toques e
/// navegação) dos Robots de cada tela, garantindo alta coesão e baixo acoplamento.
abstract interface class IAppE2EDriver {
  Future<void> settleFrames({int steps = 6, Duration stepDuration});
  Future<void> tapFinder(Finder finder);
  Future<void> tapText(String text);
  Future<void> tapIcon(IconData icon);
  Future<void> tapTooltip(String message);
  Future<void> enterText(Finder finder, String value);
  Future<void> longPressDrag(Finder from, Finder to);
  Future<void> popCurrentRoute();
  void expectVisible(Finder finder, {String? reason});
  void expectTextVisible(String text);
  void expectTextAbsent(String text);
}

/// Implementação padrão de [IAppE2EDriver] sobre [WidgetTester], compatível com
/// `flutter test` (headless) e `integration_test` (emulador/dispositivo real).
class FlutterAppE2EDriver implements IAppE2EDriver {
  final WidgetTester _tester;

  const FlutterAppE2EDriver(this._tester);

  @override
  Future<void> settleFrames({
    int steps = 6,
    Duration stepDuration = const Duration(milliseconds: 100),
  }) async {
    for (var i = 0; i < steps; i++) {
      await _tester.pump(stepDuration);
    }
  }

  @override
  Future<void> tapFinder(Finder finder) async {
    expect(finder, findsWidgets);
    await _tester.ensureVisible(finder.first);
    await _tester.pump(const Duration(milliseconds: 50));
    await _tester.tap(finder.first, warnIfMissed: false);
    await settleFrames();
  }

  @override
  Future<void> tapText(String text) => tapFinder(find.text(text));

  @override
  Future<void> tapIcon(IconData icon) => tapFinder(find.byIcon(icon));

  @override
  Future<void> tapTooltip(String message) => tapFinder(find.byTooltip(message));

  @override
  Future<void> enterText(Finder finder, String value) async {
    expect(finder, findsWidgets);
    await _tester.enterText(finder.first, value);
    await settleFrames(steps: 2);
    FocusManager.instance.primaryFocus?.unfocus();
    await settleFrames(steps: 3);
  }

  @override
  Future<void> longPressDrag(Finder from, Finder to) async {
    expect(from, findsWidgets);
    expect(to, findsWidgets);
    final start = _tester.getCenter(from.first);
    final end = _tester.getCenter(to.first);
    final gesture = await _tester.startGesture(start);
    await _tester.pump(const Duration(milliseconds: 260));
    await gesture.moveTo(end);
    await _tester.pump(const Duration(milliseconds: 120));
    await gesture.up();
    await settleFrames();
  }

  @override
  Future<void> popCurrentRoute() async {
    final scaffolds = find.byType(Scaffold);
    expect(scaffolds, findsWidgets);
    final element = _tester.element(scaffolds.last);
    Navigator.of(element).pop();
    await settleFrames();
  }

  @override
  void expectVisible(Finder finder, {String? reason}) {
    expect(finder, findsWidgets, reason: reason);
  }

  @override
  void expectTextVisible(String text) {
    expect(find.text(text), findsWidgets);
  }

  @override
  void expectTextAbsent(String text) {
    expect(find.text(text), findsNothing);
  }
}
