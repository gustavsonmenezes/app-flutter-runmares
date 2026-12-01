import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:runmares/app/app.dart';
import 'package:runmares/core/database/app_database.dart';
import 'package:runmares/core/database/app_database_provider.dart';
import 'package:runmares/features/auth/data/auth_repository_provider.dart';
import 'package:runmares/features/auth/domain/auth_user.dart';
import 'package:runmares/features/auth/presentation/pages/auth_form_page.dart';
import 'package:runmares/features/history/data/activity_repository_provider.dart';
import 'package:runmares/features/history/data/drift_activity_repository.dart';
import 'package:runmares/features/history/external/datasources/drift_activity_datasource.dart';
import 'package:runmares/features/recording/data/recording_draft_repository_provider.dart';
import 'package:runmares/features/settings/data/shared_preferences_settings_repository.dart';
import 'package:runmares/features/settings/data/settings_repository_provider.dart';
import 'package:runmares/features/statistics/presentation/providers/statistics_clock_provider.dart';
import 'package:runmares/features/sync/data/remote_activity_store_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/auth/fakes/fake_auth_repository.dart';
import '../features/recording/fakes/fake_recording_draft_repository.dart';
import '../features/sync/fakes/fake_remote_activity_store.dart';

void main() {
  late AppDatabase database;
  late FakeAuthRepository repository;
  late FakeRecordingDraftRepository draftRepository;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    database = AppDatabase(NativeDatabase.memory());
    repository = FakeAuthRepository();
    draftRepository = FakeRecordingDraftRepository();
  });

  tearDown(() async {
    await database.close();
  });

  Future<void> pumpApp(
    WidgetTester tester,
    FakeAuthRepository auth, {
    DateTime? now,
  }) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(auth),
          appDatabaseProvider.overrideWithValue(database),
          activityRepositoryProvider.overrideWithValue(
            DriftActivityRepository(DriftActivityDatasource(database)),
          ),
          recordingDraftRepositoryProvider.overrideWithValue(draftRepository),
          remoteActivityStoreProvider.overrideWithValue(
            FakeRemoteActivityStore(),
          ),
          settingsRepositoryProvider.overrideWithValue(
            SharedPreferencesSettingsRepository(prefs),
          ),
          if (now != null) statisticsClockProvider.overrideWithValue(() => now),
        ],
        child: const RunMaresApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the login page when no user is signed in', (
    tester,
  ) async {
    await pumpApp(tester, repository);

    expect(find.byType(AuthFormPage), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('logs in and shows the main shell when credentials are valid', (
    tester,
  ) async {
    await pumpApp(tester, repository);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'ana@exemplo.com');
    await tester.enterText(fields.at(1), 'senha123');
    await tester.tap(find.widgetWithText(FilledButton, 'Entrar'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Início'), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('navigates through tabs in the main shell', (tester) async {
    repository = FakeAuthRepository(
      initialUser: const AuthUser(uid: 'user-1', email: 'ana@exemplo.com'),
    );
    await pumpApp(tester, repository);

    await tester.tap(find.text('Histórico'));
    await tester.pumpAndSettle();
    expect(
      find.text('Você ainda não registrou nenhuma atividade.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Perfil'));
    await tester.pumpAndSettle();
    expect(find.text('Estatísticas'), findsOneWidget);

    await tester.tap(find.text('Início'));
    await tester.pumpAndSettle();
    expect(find.text('Pronto para o treino de hoje?'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('logs out and redirects to the login form', (tester) async {
    repository = FakeAuthRepository(
      initialUser: const AuthUser(uid: 'user-1', email: 'ana@exemplo.com'),
    );
    await pumpApp(tester, repository);

    await repository.signOut();
    await tester.pumpAndSettle();

    expect(find.text('Entrar'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('creates an account from the sign up form', (tester) async {
    await pumpApp(tester, repository);

    final switchAuthModeButton = find.byKey(const Key('switchAuthModeButton'));
    await tester.tap(switchAuthModeButton);
    await tester.pumpAndSettle();
    expect(find.text('Confirmar senha'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'ana@exemplo.com');
    await tester.enterText(fields.at(1), 'senha123');
    await tester.enterText(fields.at(2), 'senha123');
    await tester.tap(find.widgetWithText(FilledButton, 'Criar conta'));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
