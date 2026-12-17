// Czujniki: obracanie widoku 3D ruchem telefonu.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

// Przycisk, który włącza sterowanie ruchem.
class MotionButton extends StatefulWidget {
  const MotionButton({super.key, required this.onMove});
  // Oddaje: obrót w bok i pochylenie.
  final void Function(double yaw, double tilt) onMove;

  @override
  State<MotionButton> createState() => _MotionButtonState();
}

class _MotionButtonState extends State<MotionButton>
    with WidgetsBindingObserver {
  // Czy sterowanie jest włączone?
  bool _enabled = false;
  // Czy ten ekran widać?
  bool _visible = true;
  // Akcelerometr: gdzie jest dół.
  StreamSubscription<AccelerometerEvent>? _gravity;
  // Żyroskop: jak szybko obraca się telefon.
  StreamSubscription<GyroscopeEvent>? _rotation;

  // Słuchaj, czy aplikacja idzie w tło.
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  // Inny ekran zasłonił ten? Sprawdź czujniki.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _visible = ModalRoute.isCurrentOf(context) ?? true;
    _update();
  }

  // Aplikacja w tle lub z powrotem.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _update();

  // Włącz albo wyłącz czujniki.
  void _update() {
    // Wyłączone lub niewidoczne: oszczędzaj baterię.
    if (!_enabled ||
        !_visible ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      _stop();
      return;
    }
    // Już działa.
    if (_rotation != null) return;

    // Odczyt co 40 ms, czyli 25 razy na sekundę.
    const period = Duration(milliseconds: 40);
    // Ostatni odczyt i jego czas.
    AccelerometerEvent? gravity;
    DateTime? last;
    // Zapamiętuj, gdzie jest dół.
    _gravity = accelerometerEventStream(samplingPeriod: period)
        .listen((event) => gravity = event, onError: _failed);
    // Każdy odczyt żyroskopu rusza kamerą.
    _rotation = gyroscopeEventStream(samplingPeriod: period).listen((event) {
      final g = gravity;
      final previous = last;
      last = event.timestamp;
      // Za mało danych, czekaj na następny odczyt.
      if (g == null || previous == null) return;

      // Ile sekund minęło od ostatniego odczytu.
      final seconds = event.timestamp.difference(previous).inMicroseconds / 1e6;
      // Prędkość obrotu w bok. Działa też, gdy trzymasz telefon poziomo.
      final yawSpeed = (event.x * g.x + event.y * g.y + event.z * g.z) / 9.81;
      // Pochylenie telefonu. 9.81 to przyspieszenie ziemskie.
      final tilt = math.acos((g.z / 9.81).clamp(-1, 1));
      // Prędkość * czas = kąt. Za duże skoki obcinamy.
      widget.onMove(yawSpeed * seconds.clamp(0, .1), tilt.clamp(.12, 1.5));
    }, onError: _failed);
  }

  // Telefon nie ma czujnika: wyłącz i pokaż błąd.
  void _failed(Object error) {
    _stop();
    if (!mounted) return;
    setState(() => _enabled = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Nie udało się odczytać żyroskopu i akcelerometru.'),
      ),
    );
  }

  // Przestań czytać czujniki.
  void _stop() {
    _gravity?.cancel();
    _rotation?.cancel();
    _gravity = null;
    _rotation = null;
  }

  // Sprzątanie.
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stop();
    super.dispose();
  }

  // Ikona włącz / wyłącz.
  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: _enabled ? 'Wyłącz sterowanie ruchem' : 'Steruj ruchem telefonu',
    isSelected: _enabled,
    icon: const Icon(Icons.screen_rotation_alt),
    selectedIcon: const Icon(Icons.screen_rotation_alt, color: Colors.teal),
    onPressed: () {
      setState(() => _enabled = !_enabled);
      _update();
    },
  );
}
