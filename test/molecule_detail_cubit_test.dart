import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:molecule_catalog_flutter/common/settings/app_settings_cubit.dart';
import 'package:molecule_catalog_flutter/l10n/app_localizations.dart';
import 'package:molecule_catalog_flutter/features/molecule/presentation/view/molecule_detail_screen.dart';

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:molecule_catalog_flutter/common/network/load_exception.dart';
import 'package:molecule_catalog_flutter/features/mechanism/domain/i_mechanism_repository.dart';
import 'package:molecule_catalog_flutter/features/mechanism/domain/mechanism_model.dart';
import 'package:molecule_catalog_flutter/features/molecule/domain/i_molecule_repository.dart';
import 'package:molecule_catalog_flutter/features/molecule/domain/molecule_model.dart';
import 'package:molecule_catalog_flutter/features/molecule/domain/molecule_page_model.dart';
import 'package:molecule_catalog_flutter/features/molecule/presentation/bloc/detail/molecule_detail_cubit.dart';
import 'package:molecule_catalog_flutter/features/molecule/presentation/bloc/detail/molecule_detail_state.dart';

class Molecules implements IMoleculeRepository {
  int calls = 0;
  Future<MoleculeModel?> Function(String) request = (id) async =>
      MoleculeModel(id: id);
  @override
  Future<MoleculeModel?> getMolecule(String id) {
    calls++;
    return request(id);
  }

  @override
  Future<MoleculePageModel> getMolecules({String query = '', int offset = 0}) =>
      throw UnimplementedError();
}

class Mechanisms implements IMechanismRepository {
  int calls = 0;
  Future<List<MechanismModel>> Function(String) request = (id) async => [];
  @override
  Future<List<MechanismModel>> getMechanismsForMolecule(String id) {
    calls++;
    return request(id);
  }

  @override
  Future<MechanismModel?> getMechanismForMolecule(String id, int mechanismId) =>
      throw UnimplementedError();
}

void main() {
  late Molecules molecules;
  late Mechanisms mechanisms;
  late MoleculeDetailCubit cubit;
  setUp(() {
    molecules = Molecules();
    mechanisms = Mechanisms();
    cubit = MoleculeDetailCubit(molecules, mechanisms);
  });
  tearDown(() async {
    if (!cubit.isClosed) await cubit.close();
  });

  test('molecule is shown while mechanisms are pending, then survives their failure', () async {
    final response = Completer<List<MechanismModel>>();
    mechanisms.request = (_) => response.future;
    final loading = cubit.load('A');
    await pumpEventQueue();
    final loaded = cubit.state as MoleculeDetailLoaded;
    expect(loaded.molecule.id, 'A');
    expect(loaded.mechanismsState, isA<MoleculeMechanismsLoading>());
    response.completeError(const NetworkLoadException());
    await loading;
    expect(
      (cubit.state as MoleculeDetailLoaded).molecule,
      same(loaded.molecule),
    );
    expect(
      (cubit.state as MoleculeDetailLoaded).mechanismsState,
      isA<MoleculeMechanismsFailure>(),
    );
  });

  test('retry reloads only mechanisms and ignores duplicate clicks', () async {
    mechanisms.request = (_) async => throw const NetworkLoadException();
    await cubit.load('A');
    final molecule = (cubit.state as MoleculeDetailLoaded).molecule;
    final response = Completer<List<MechanismModel>>();
    mechanisms.request = (_) => response.future;
    final retry = cubit.retryMechanisms();
    await cubit.retryMechanisms();
    expect(molecules.calls, 1);
    expect(mechanisms.calls, 2);
    expect((cubit.state as MoleculeDetailLoaded).molecule, same(molecule));
    response.complete([]);
    await retry;
    expect(
      (cubit.state as MoleculeDetailLoaded).mechanismsState,
      isA<MoleculeMechanismsLoaded>(),
    );
  });

  test(
    'mechanism failure before the molecule arrives is handled separately',
    () async {
      final response = Completer<MoleculeModel?>();
      molecules.request = (_) => response.future;
      mechanisms.request = (_) async => throw const TimeoutLoadException();
      final loading = cubit.load('A');
      await pumpEventQueue();
      expect(cubit.state, isA<MoleculeDetailInitial>());
      response.complete(const MoleculeModel(id: 'A'));
      await loading;
      expect(
        (cubit.state as MoleculeDetailLoaded).mechanismsState,
        isA<MoleculeMechanismsFailure>(),
      );
    },
  );

  test('primary molecule error still produces a full detail error', () async {
    molecules.request = (_) async => throw const NetworkLoadException();
    await cubit.load('A');
    expect(cubit.state, isA<MoleculeDetailFailure>());
  });

  test('closing the screen during mechanisms loading is safe', () async {
    final response = Completer<List<MechanismModel>>();
    mechanisms.request = (_) => response.future;
    final loading = cubit.load('A');
    await pumpEventQueue();
    await cubit.close();
    response.completeError(const NetworkLoadException());
    await loading;
  });

  test('an old mechanisms retry cannot overwrite a new molecule', () async {
    mechanisms.request = (_) async => throw const NetworkLoadException();
    await cubit.load('A');
    final oldResponse = Completer<List<MechanismModel>>();
    mechanisms.request = (_) => oldResponse.future;
    final retry = cubit.retryMechanisms();
    mechanisms.request = (_) async => [];
    await cubit.load('B');
    oldResponse.completeError(const TimeoutLoadException());
    await retry;
    final state = cubit.state as MoleculeDetailLoaded;
    expect(state.molecule.id, 'B');
    expect(state.mechanismsState, isA<MoleculeMechanismsLoaded>());
  });
  testWidgets(
    'mechanism error and retry keep the molecule and missing-data labels visible',
    (tester) async {
      molecules.request = (_) async =>
          const MoleculeModel(id: 'A', name: 'TEST MOLECULE');
      mechanisms.request = (_) async => throw const NetworkLoadException();
      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<IMoleculeRepository>.value(value: molecules),
            RepositoryProvider<IMechanismRepository>.value(value: mechanisms),
          ],
          child: BlocProvider(
            create: (_) => AppSettingsCubit(),
            child: const MaterialApp(
              locale: Locale('ru'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: MoleculeDetailScreen(id: 'A'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('TEST MOLECULE'), findsOneWidget);
      expect(find.textContaining('Нет данных'), findsNWidgets(2));
      expect(find.text('Повторить'), findsOneWidget);
      mechanisms.request = (_) async => [];
      await tester.ensureVisible(find.text('Повторить'));
      await tester.tap(find.text('Повторить'));
      await tester.pumpAndSettle();
      expect(molecules.calls, 1);
      expect(mechanisms.calls, 2);
      expect(find.text('Повторить'), findsNothing);
      expect(find.text('TEST MOLECULE'), findsOneWidget);
    },
  );
}
