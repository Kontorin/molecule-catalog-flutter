import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'common/navigation/app_router.dart';
import 'common/network/dio_client.dart';
import 'common/settings/app_settings_cubit.dart';
import 'common/settings/app_settings_state.dart';
import 'common/settings/settings_storage.dart';
import 'common/theme/app_theme.dart';
import 'features/mechanism/data/api/mechanism_api.dart';
import 'features/mechanism/data/data_sources/network_mechanism_data_source.dart';
import 'features/mechanism/data/mechanism_repository.dart';
import 'features/mechanism/domain/i_mechanism_repository.dart';
import 'features/molecule/data/api/molecule_api.dart';
import 'features/molecule/data/data_sources/i_local_molecule_data_source.dart';
import 'features/molecule/data/data_sources/local_molecule_data_source.dart';
import 'features/molecule/data/data_sources/network_molecule_data_source.dart';
import 'features/molecule/data/favorites_repository.dart';
import 'features/molecule/data/molecule_repository.dart';
import 'features/molecule/domain/i_favorites_repository.dart';
import 'features/molecule/domain/i_molecule_repository.dart';
import 'features/molecule/presentation/bloc/favorites/favorites_cubit.dart';
import 'features/molecule/presentation/bloc/list/molecule_list_cubit.dart';
import 'l10n/app_localizations.dart';

class App extends StatefulWidget {
  const App({super.key, required this.settings});

  final SettingsStorage settings;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  final Dio _dio = DioClient.create();
  final GoRouter _router = AppRouter.create();

  @override
  void dispose() {
    _router.dispose();
    _dio.close(force: true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ILocalMoleculeDataSource>(
          create: (context) =>
              LocalMoleculeDataSource(SharedPreferencesAsync()),
        ),
        RepositoryProvider<IMoleculeRepository>(
          create: (context) => MoleculeRepository(
            NetworkMoleculeDataSource(MoleculeApi(_dio)),
            context.read<ILocalMoleculeDataSource>(),
          ),
        ),
        RepositoryProvider<IFavoritesRepository>(
          create: (context) =>
              FavoritesRepository(context.read<ILocalMoleculeDataSource>()),
        ),
        RepositoryProvider<IMechanismRepository>(
          create: (context) => MechanismRepository(
            NetworkMechanismDataSource(MechanismApi(_dio)),
          ),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => AppSettingsCubit(widget.settings)),
          BlocProvider(
            lazy: false,
            create: (context) =>
                FavoritesCubit(context.read<IFavoritesRepository>())..load(),
          ),
          BlocProvider(
            create: (context) =>
                MoleculeListCubit(context.read<IMoleculeRepository>())..load(),
          ),
        ],
        child: BlocBuilder<AppSettingsCubit, AppSettingsState>(
          builder: (context, state) {
            return MaterialApp.router(
              debugShowCheckedModeBanner: false,
              onGenerateTitle: (context) =>
                  AppLocalizations.of(context)!.catalogTitle,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: state.themeMode,
              locale: state.locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: _router,
            );
          },
        ),
      ),
    );
  }
}
