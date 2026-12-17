// Główny widżet: tworzy dane aplikacji i ustawia wygląd.

import 'dart:async';

import 'package:flutter/material.dart';

import 'account/account_session.dart';
import 'projects/projects_controller.dart';
import 'projects/projects_page.dart';
import 'storage/project_store.dart';

// Cała aplikacja.
class RoomPlannerApp extends StatefulWidget {
  const RoomPlannerApp({super.key});

  @override
  State<RoomPlannerApp> createState() => _RoomPlannerAppState();
}

class _RoomPlannerAppState extends State<RoomPlannerApp> {
  // Lista pokoi, wspólna dla całej aplikacji.
  final _projects = ProjectsController(ProjectStore());
  // Zalogowany użytkownik, wspólny dla całej aplikacji.
  final _account = AccountSession();

  // Działa raz, przy starcie.
  @override
  void initState() {
    super.initState();
    // Wczytaj pokoje z bazy.
    unawaited(_projects.load());
    // Połącz się z Firebase.
    unawaited(_account.initialize());
  }

  // Sprzątanie przy zamknięciu.
  @override
  void dispose() {
    _projects.dispose();
    _account.dispose();
    super.dispose();
  }

  // Wygląd i pierwszy ekran.
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Room Planner',
    // Kolory aplikacji.
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xff42695d),
        surface: const Color(0xfff8f8f5),
      ),
      scaffoldBackgroundColor: const Color(0xfff8f8f5),
    ),
    // Pierwszy ekran to lista pokoi.
    home: ProjectsPage(controller: _projects, account: _account),
  );
}
