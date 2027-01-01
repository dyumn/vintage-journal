import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vintage_journal/core/theme/app_theme.dart';
import 'package:vintage_journal/core/theme/font_preset.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/core/theme/vintage_glass.dart';

Widget _host({required Brightness brightness, required Widget child}) {
  return MaterialApp(
    theme: buildAppTheme(
      brightness: brightness,
      fontPreset: FontPreset.antiquePress,
    ),
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  group('VintageGlassSurface', () {
    for (final brightness in Brightness.values) {
      final tokens = brightness == Brightness.dark
          ? VintageColors.obsidian
          : VintageColors.parchment;

      testWidgets('${brightness.name}: blurs, clips and tints warm glass', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(
            brightness: brightness,
            child: const VintageGlassSurface(
              key: ValueKey('glass'),
              borderRadius: BorderRadius.all(Radius.circular(16)),
              child: SizedBox(width: 200, height: 80, child: Text('Glass')),
            ),
          ),
        );

        expect(find.text('Glass'), findsOneWidget);
        expect(find.byType(BackdropFilter), findsOneWidget);
        final clip = tester.widget<ClipRRect>(find.byType(ClipRRect));
        expect(clip.borderRadius, BorderRadius.circular(16));

        final container = tester.widget<AnimatedContainer>(
          find.byType(AnimatedContainer),
        );
        final decoration = container.decoration! as BoxDecoration;
        final gradient = decoration.gradient! as LinearGradient;
        final mid = gradient.colors[1];
        expect(mid.r, closeTo(tokens.bgSurface.r, 0.001));
        expect(mid.g, closeTo(tokens.bgSurface.g, 0.001));
        expect(mid.b, closeTo(tokens.bgSurface.b, 0.001));
        expect(
          mid.a,
          closeTo(
            VintageGlassSurface.defaultOpacity(brightness),
            0.001,
          ),
        );
        expect(decoration.border, isNotNull);
      });
    }

    testWidgets('honours explicit tint, opacity and padding', (tester) async {
      await tester.pumpWidget(
        _host(
          brightness: Brightness.light,
          child: const VintageGlassSurface(
            opacity: 0.2,
            tint: Colors.black,
            padding: EdgeInsets.all(12),
            child: SizedBox(width: 80, height: 40),
          ),
        ),
      );
      final decoration =
          tester.widget<AnimatedContainer>(find.byType(AnimatedContainer))
              .decoration! as BoxDecoration;
      final gradient = decoration.gradient! as LinearGradient;
      expect(gradient.colors[1].a, closeTo(0.2, 0.001));
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Padding && widget.padding == const EdgeInsets.all(12),
        ),
        findsOneWidget,
      );
    });
  });

  group('FrostedFadeEdge', () {
    testWidgets('light header edge fades from parchment canvas downward', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          brightness: Brightness.light,
          child: const FrostedFadeEdge(
            key: ValueKey('fade'),
            height: 24,
            fromTop: true,
          ),
        ),
      );
      final box = tester.widget<SizedBox>(
        find
            .descendant(
              of: find.byKey(const ValueKey('fade')),
              matching: find.byType(SizedBox),
            )
            .last,
      );
      expect(box.height, 24);
      final decoration =
          tester
                  .widget<DecoratedBox>(
                    find.descendant(
                      of: find.byKey(const ValueKey('fade')),
                      matching: find.byType(DecoratedBox),
                    ),
                  )
                  .decoration
              as BoxDecoration;
      final gradient = decoration.gradient! as LinearGradient;
      expect(gradient.begin, Alignment.topCenter);
      expect(gradient.end, Alignment.bottomCenter);
      expect(gradient.colors.first.a, closeTo(0.94, 0.001));
      expect(gradient.colors.last.a, 0);
      final first = gradient.colors.first;
      final canvas = VintageColors.parchment.bgCanvas;
      expect(first.r, closeTo(canvas.r, 0.001));
      expect(first.g, closeTo(canvas.g, 0.001));
      expect(first.b, closeTo(canvas.b, 0.001));
      expect(find.byType(IgnorePointer), findsWidgets);
    });

    testWidgets('dark footer edge fades upward from obsidian canvas', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          brightness: Brightness.dark,
          child: const FrostedFadeEdge(
            key: ValueKey('fade'),
            height: 14,
            fromTop: false,
          ),
        ),
      );
      final decoration =
          tester
                  .widget<DecoratedBox>(
                    find.descendant(
                      of: find.byKey(const ValueKey('fade')),
                      matching: find.byType(DecoratedBox),
                    ),
                  )
                  .decoration
              as BoxDecoration;
      final gradient = decoration.gradient! as LinearGradient;
      expect(gradient.begin, Alignment.bottomCenter);
      expect(gradient.end, Alignment.topCenter);
      final canvas = VintageColors.obsidian.bgCanvas;
      expect(gradient.colors.first.b, closeTo(canvas.b, 0.001));
      expect(gradient.colors.last.a, 0);
    });
  });
}
