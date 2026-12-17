// Test czujników: mają działać tylko, gdy widać ekran.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:room_planer/visual/motion_button.dart';

void main() {
  testWidgets(
    'motion stops under another route and resumes only when visible',
    (tester) async {
      // Kanały, którymi Flutter rozmawia z czujnikami.
      const sensors = MethodChannel(
        'dev.fluttercommunity.plus/sensors/gyroscope',
      );
      const accelerometer = MethodChannel(
        'dev.fluttercommunity.plus/sensors/accelerometer',
      );
      const settings = MethodChannel(
        'dev.fluttercommunity.plus/sensors/method',
      );
      // Liczymy włączenia i wyłączenia żyroskopu.
      var listens = 0, cancels = 0;
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      // Udawane czujniki.
      messenger.setMockMethodCallHandler(sensors, (call) async {
        if (call.method == 'listen') listens++;
        if (call.method == 'cancel') cancels++;
        return null;
      });
      messenger.setMockMethodCallHandler(accelerometer, (_) async => null);
      messenger.setMockMethodCallHandler(settings, (_) async => null);
      // Aplikacja jest na ekranie.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      // Po teście: posprzątaj.
      addTearDown(() {
        messenger.setMockMethodCallHandler(sensors, null);
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
      });
      try {
        final navigator = GlobalKey<NavigatorState>();
        // Pokaż przycisk i włącz sterowanie.
        await tester.pumpWidget(
          MaterialApp(
            navigatorKey: navigator,
            home: Scaffold(body: MotionButton(onMove: (_, _) {})),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Steruj ruchem telefonu'));
        await tester.pumpAndSettle();
        // Żyroskop włączony raz.
        expect(listens, 1);
        expect(cancels, 0);

        // Zasłoń ekran innym ekranem.
        unawaited(
          navigator.currentState!.push<void>(
            MaterialPageRoute(
              builder: (_) => const Scaffold(body: Text('Inny ekran')),
            ),
          ),
        );
        await tester.pumpAndSettle();
        // Żyroskop się wyłączył.
        expect(cancels, 1);

        // Wróć z tła. Ekran dalej zasłonięty, więc czujnik śpi.
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        await tester.pump();
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();
        expect(listens, 1);

        // Odsłoń ekran: czujnik znów działa.
        navigator.currentState!.pop();
        await tester.pumpAndSettle();
        expect(listens, 2);
        // Aplikacja w tle: czujnik wyłączony.
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        await tester.pump();
        expect(cancels, 2);
        // Powrót: czujnik włączony.
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();
        expect(listens, 3);

        // Usuń przycisk: czujnik wyłączony.
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        expect(cancels, 3);
        expect(tester.takeException(), isNull);
      } finally {
        messenger.setMockMethodCallHandler(accelerometer, null);
        messenger.setMockMethodCallHandler(settings, null);
      }
    },
  );
}
