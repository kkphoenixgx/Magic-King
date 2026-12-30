import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:magic_king/core/performance/ambient_clock_scope.dart';
import 'package:magic_king/widgets/bubble_highlights_overlay.dart';
import 'package:magic_king/widgets/element_medallion_badge.dart';
import 'package:magic_king/widgets/excalidraw_heart_icon.dart';
import 'package:magic_king/widgets/excalidraw_ink_overlays.dart';
import 'package:magic_king/widgets/mystic_eye_widget.dart';
import 'package:magic_king/widgets/mystic_pointer_scope.dart';
import 'package:magic_king/widgets/starry_bubble_button.dart';

Widget _wrapLandscape(Widget child, {bool disableAnimations = false}) {
  return ScreenUtilInit(
    designSize: const Size(915, 412),
    minTextAdapt: true,
    splitScreenMode: true,
    builder: (_, _) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(
          size: const Size(915, 412),
          disableAnimations: disableAnimations,
        ),
        child: Scaffold(body: child),
      ),
    ),
  );
}

void main() {
  group('MysticEyeWidget.computeClampedPupilOffset', () {
    test('retorna Offset.zero quando delta é zero', () {
      final offset = MysticEyeWidget.computeClampedPupilOffset(
        delta: Offset.zero,
        width: 140,
        height: 140 / MysticEyeWidget.imageAspectRatio,
      );
      expect(offset, Offset.zero);
    });

    test('mantém pupila estritamente dentro da elipse inclinada em 360°', () {
      const width = 160.0;
      const height = width / MysticEyeWidget.imageAspectRatio;
      final maxU = width * MysticEyeWidget.maxTravelMajorFactor;
      final maxV = height * MysticEyeWidget.maxTravelMinorFactor;
      final cosA = math.cos(MysticEyeWidget.eyeAxisAngleRad);
      final sinA = math.sin(MysticEyeWidget.eyeAxisAngleRad);

      for (var deg = 0; deg < 360; deg += 15) {
        final rad = deg * math.pi / 180.0;
        final delta = Offset(math.cos(rad) * 1000.0, math.sin(rad) * 1000.0);
        final out = MysticEyeWidget.computeClampedPupilOffset(
          delta: delta,
          width: width,
          height: height,
        );

        // Converte de volta para o referencial inclinado do olho
        final u = out.dx * cosA + out.dy * sinA;
        final v = -out.dx * sinA + out.dy * cosA;
        final ellipseNorm = (u / maxU) * (u / maxU) + (v / maxV) * (v / maxV);

        expect(out.distance, greaterThan(0.5));
        expect(ellipseNorm, lessThanOrEqualTo(1.0001));

        // Direção do olhar deve acompanhar o vetor original (produto escalar > 0)
        final dot = out.dx * delta.dx + out.dy * delta.dy;
        expect(dot, greaterThan(0.0));
      }
    });

    test('retorna Offset.zero para entradas NaN, Infinity ou dimensões inválidas',
        () {
      expect(
        MysticEyeWidget.computeClampedPupilOffset(
          delta: const Offset(double.nan, 10),
          width: 140,
          height: 90,
        ),
        Offset.zero,
      );
      expect(
        MysticEyeWidget.computeClampedPupilOffset(
          delta: const Offset(10, double.infinity),
          width: 140,
          height: 90,
        ),
        Offset.zero,
      );
      expect(
        MysticEyeWidget.computeClampedPupilOffset(
          delta: const Offset(1e200, 1e200),
          width: 140,
          height: 90,
        ),
        Offset.zero,
      );
      expect(
        MysticEyeWidget.computeClampedPupilOffset(
          delta: const Offset(50, 20),
          width: double.nan,
          height: 90,
        ),
        Offset.zero,
      );
      expect(
        MysticEyeWidget.computeClampedPupilOffset(
          delta: const Offset(50, 20),
          width: 140,
          height: double.infinity,
        ),
        Offset.zero,
      );
      expect(
        MysticEyeWidget.computeClampedPupilOffset(
          delta: const Offset(50, 20),
          width: -20,
          height: 90,
        ),
        Offset.zero,
      );
    });
  });

  group('MysticPointerScope e MysticEyeWidget', () {
    testWidgets(
      'captura toque sem rebuildar a árvore filha e retorna a null após 1.8s',
      (tester) async {
        tester.view.physicalSize = const Size(915, 412);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        var childBuilds = 0;
        final controller = MysticPointerController();
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          _wrapLandscape(
            MysticPointerScope(
              controller: controller,
              child: Builder(
                builder: (_) {
                  childBuilds++;
                  return const Stack(
                    children: [
                      Center(child: MysticEyeWidget(width: 140)),
                    ],
                  );
                },
              ),
            ),
          ),
        );
        await tester.pump();
        expect(childBuilds, 1);
        expect(controller.value, isNull);

        await tester.tapAt(const Offset(780, 90));
        await tester.pump(const Duration(milliseconds: 120));

        expect(controller.value, const Offset(780, 90));
        expect(childBuilds, 1); // ZERO rebuilds da sub-árvore!

        // Após 1.8s sem interação retorna suavemente ao centro (null)
        await tester.pump(const Duration(milliseconds: 1850));
        expect(controller.value, isNull);
        await tester.pump(const Duration(milliseconds: 420));
        expect(childBuilds, 1);
      },
    );

    testWidgets(
      'encerra sem vazamento de Timer mesmo se teste terminar logo após toque',
      (tester) async {
        tester.view.physicalSize = const Size(915, 412);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          _wrapLandscape(
            const MysticPointerScope(
              child: Center(
                child: MysticEyeWidget(
                  width: 120,
                  overrideTarget: Offset(820, 60),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.tapAt(const Offset(120, 320));
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.byType(MysticEyeWidget), findsOneWidget);
      },
    );

    testWidgets(
      'renderiza SizedBox.shrink para width <= 0 ou não finito e suporta didUpdateWidget/dispose',
      (tester) async {
        tester.view.physicalSize = const Size(915, 412);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        for (final invalidWidth in const [
          0.0,
          -20.0,
          double.nan,
          double.infinity,
        ]) {
          await tester.pumpWidget(
            _wrapLandscape(
              MysticPointerScope(
                child: Center(
                  child: MysticEyeWidget(width: invalidWidth),
                ),
              ),
            ),
          );
          await tester.pump();
          expect(
            find.descendant(
              of: find.byType(MysticEyeWidget),
              matching: find.byType(CustomPaint),
            ),
            findsNothing,
          );
          expect(tester.getSize(find.byType(MysticEyeWidget)), Size.zero);
        }

        // didUpdateWidget de width, overrideTarget e idleResetDuration + dispose durante animação.
        await tester.pumpWidget(
          _wrapLandscape(
            const MysticPointerScope(
              idleResetDuration: Duration(milliseconds: 1200),
              child: Center(
                child: MysticEyeWidget(
                  width: 120,
                  overrideTarget: Offset(700, 100),
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        await tester.pumpWidget(
          _wrapLandscape(
            const MysticPointerScope(
              idleResetDuration: Duration(milliseconds: 300),
              child: Center(
                child: MysticEyeWidget(
                  width: 160,
                  overrideTarget: null,
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.tapAt(const Offset(200, 120));
        await tester.pump(const Duration(milliseconds: 40));

        // Desmonta imediatamente no meio do glide + timer ativo.
        await tester.pumpWidget(_wrapLandscape(const SizedBox.shrink()));
        await tester.pump(const Duration(milliseconds: 500));
      },
    );
  });

  group('ExcalidrawHeartIcon, OrbitalMedallionAnchor e Overlays', () {
    testWidgets(
      'ExcalidrawHeartIcon(animateBeat: true) para completamente sob disableAnimations',
      (tester) async {
        await tester.pumpWidget(
          _wrapLandscape(
            disableAnimations: true,
            const Center(
              child: ExcalidrawHeartIcon(
                size: 16,
                animateBeat: true,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ExcalidrawHeartIcon), findsOneWidget);
      },
    );

    testWidgets(
      'ExcalidrawHeartIcon(animateBeat: true) para completamente sob AmbientClockScope(enabled: false)',
      (tester) async {
        await tester.pumpWidget(
          _wrapLandscape(
            const AmbientClockScope(
              enabled: false,
              child: Center(
                child: ExcalidrawHeartIcon(
                  size: 16,
                  animateBeat: true,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ExcalidrawHeartIcon), findsOneWidget);
      },
    );

    testWidgets(
      'SketchyWaveLine(waves: 0), WaveInkWispsOverlay e SketchyImpactTicksOverlay respeitam limites e ambient disabled',
      (tester) async {
        await tester.pumpWidget(
          _wrapLandscape(
            const AmbientClockScope(
              enabled: false,
              child: Column(
                children: [
                  SizedBox(
                    width: 120,
                    height: 8,
                    child: SketchyWaveLine(waves: 0),
                  ),
                  SizedBox(
                    width: 120,
                    height: 8,
                    child: SketchyWaveLine(waves: -3),
                  ),
                  SizedBox(
                    width: 120,
                    height: 40,
                    child: WaveInkWispsOverlay(opacity: 1.8),
                  ),
                  SizedBox(
                    width: 120,
                    height: 40,
                    child: SketchyImpactTicksOverlay(
                      isHovered: false,
                      isPressed: false,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Troca hover/press com ambient desabilitado deve fazer snap imediato.
        await tester.pumpWidget(
          _wrapLandscape(
            const AmbientClockScope(
              enabled: false,
              child: SizedBox(
                width: 120,
                height: 40,
                child: SketchyImpactTicksOverlay(
                  isHovered: true,
                  isPressed: true,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(SketchyImpactTicksOverlay), findsOneWidget);
      },
    );

    test('OrbitalMedallionAnchor implementa == e hashCode por valor', () {
      const a = OrbitalMedallionAnchor(
        assetPath: ElementAssets.tempo,
        alignmentX: -0.5,
        alignmentY: 0.2,
        size: 18,
        phaseOffset: 1.0,
      );
      final b = OrbitalMedallionAnchor(
        assetPath: ElementAssets.tempo,
        alignmentX: -0.5,
        alignmentY: 0.2,
        size: 18,
        phaseOffset: 1.0,
      );
      const diffAsset = OrbitalMedallionAnchor(
        assetPath: ElementAssets.fogo,
        alignmentX: -0.5,
        alignmentY: 0.2,
        size: 18,
        phaseOffset: 1.0,
      );
      const diffPhase = OrbitalMedallionAnchor(
        assetPath: ElementAssets.tempo,
        alignmentX: -0.5,
        alignmentY: 0.2,
        size: 18,
        phaseOffset: 2.0,
      );

      expect(a, equals(b));
      expect(a.hashCode, equals(b.hashCode));
      expect(a, isNot(equals(diffAsset)));
      expect(a, isNot(equals(diffPhase)));
    });

    testWidgets('AmbientClockScope atualiza period e alterna enabled com segurança',
        (tester) async {
      Animation<double>? capturedClock;

      Widget buildTree({required bool enabled, required Duration period}) {
        return _wrapLandscape(
          AmbientClockScope(
            enabled: enabled,
            period: period,
            child: Builder(
              builder: (ctx) {
                capturedClock = AmbientClockScope.maybeOf(ctx);
                return const SizedBox.shrink();
              },
            ),
          ),
        );
      }

      await tester.pumpWidget(
        buildTree(enabled: true, period: const Duration(seconds: 2)),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(capturedClock, isNotNull);
      final valueBefore = capturedClock!.value;

      // Atualiza period enquanto está rodando: deve continuar avançando no novo período.
      await tester.pumpWidget(
        buildTree(enabled: true, period: const Duration(milliseconds: 500)),
      );
      await tester.pump(const Duration(milliseconds: 120));
      expect(capturedClock!.value, isNot(equals(valueBefore)));

      // Desabilita o escopo: ticker deve parar completamente e passar em pumpAndSettle.
      await tester.pumpWidget(
        buildTree(enabled: false, period: const Duration(milliseconds: 500)),
      );
      await tester.pumpAndSettle();
      final stoppedValue = capturedClock!.value;
      await tester.pump(const Duration(milliseconds: 200));
      expect(capturedClock!.value, equals(stoppedValue));
    });
  });

  group('AmbientClockScope e widgets otimizados', () {
    testWidgets('respeita disableAnimations e AmbientClockScope(enabled: false)',
        (tester) async {
      bool? animateDisabledByMedia;
      bool? animateDisabledByScope;

      await tester.pumpWidget(
        _wrapLandscape(
          disableAnimations: true,
          Builder(
            builder: (ctx) {
              animateDisabledByMedia = shouldAnimateAmbient(ctx);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(animateDisabledByMedia, isFalse);

      await tester.pumpWidget(
        _wrapLandscape(
          AmbientClockScope(
            enabled: false,
            child: Builder(
              builder: (ctx) {
                animateDisabledByScope = shouldAnimateAmbient(ctx);
                return const Column(
                  children: [
                    SizedBox(
                      width: 120,
                      height: 44,
                      child: SketchyBorderOverlay(),
                    ),
                    SizedBox(
                      width: 120,
                      height: 44,
                      child: BubbleHighlightsOverlay(animate: false),
                    ),
                    SizedBox(
                      width: 120,
                      height: 80,
                      child: OrbitingElementMedallions(
                        anchors: [
                          OrbitalMedallionAnchor(
                            assetPath: ElementAssets.agua,
                            alignmentX: -0.7,
                            alignmentY: 0.0,
                          ),
                          OrbitalMedallionAnchor(
                            assetPath: ElementAssets.fogo,
                            alignmentX: 0.7,
                            alignmentY: 0.0,
                            phaseOffset: 1.5,
                          ),
                        ],
                      ),
                    ),
                    StarryBubbleButton(
                      label: 'Desabilitado',
                      onTap: null,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(animateDisabledByScope, isFalse);
      expect(find.text('Desabilitado'), findsOneWidget);
    });
  });
}
