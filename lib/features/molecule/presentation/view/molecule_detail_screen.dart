import 'package:flutter/material.dart';

import '../utils/molecule_presentation.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../common/layout/breakpoints.dart';
import '../../../../common/navigation/app_routes.dart';
import '../../../../common/widgets/app_settings_actions.dart';
import '../../../../common/widgets/load_error_view.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../mechanism/domain/i_mechanism_repository.dart';
import '../../domain/i_molecule_repository.dart';
import '../../domain/molecule_model.dart';
import '../bloc/detail/molecule_detail_cubit.dart';
import '../bloc/detail/molecule_detail_state.dart';
import '../utils/catalog_value_presentation.dart';
import '../utils/molecule_properties_presentation.dart';
import 'widgets/favorite_button.dart';
import 'widgets/molecule_structure_image.dart';

class MoleculeDetailScreen extends StatelessWidget {
  const MoleculeDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocProvider(
      create: (context) => MoleculeDetailCubit(
        context.read<IMoleculeRepository>(),
        context.read<IMechanismRepository>(),
      )..load(id),
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Text(l10n.catalogTitle),
          actions: [
            if (!Breakpoints.isExpanded(context)) const AppSettingsActions(),
          ],
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: TextButton.icon(
                  icon: const Icon(Icons.arrow_back),
                  label: Text(l10n.back),
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go(AppRoutes.list);
                    }
                  },
                ),
              ),
              Expanded(
                child: BlocBuilder<MoleculeDetailCubit, MoleculeDetailState>(
                  builder: (context, state) {
                    return switch (state) {
                      MoleculeDetailInitial() => const Center(
                        child: CircularProgressIndicator(),
                      ),
                      MoleculeDetailNotFound() => Center(
                        child: Text(l10n.moleculeNotFound),
                      ),
                      MoleculeDetailFailure(:final error) => LoadErrorView(
                        error: error,
                        onRetry: () =>
                            context.read<MoleculeDetailCubit>().load(id),
                      ),
                      MoleculeDetailLoaded(
                        :final molecule,
                        :final mechanismsState,
                      ) =>
                        _MoleculeDetails(
                          molecule: molecule,
                          mechanismsState: mechanismsState,
                        ),
                    };
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoleculeDetails extends StatelessWidget {
  const _MoleculeDetails({
    required this.molecule,
    required this.mechanismsState,
  });

  final MoleculeModel molecule;
  final MoleculeMechanismsState mechanismsState;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: SizedBox(
        width: double.infinity,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        molecule.displayName,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    FavoriteButton(molecule: molecule),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  molecule.id,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontFamily: 'monospace',
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: SizedBox(
                    width: 280,
                    child: MoleculeStructureImage(molecule: molecule),
                  ),
                ),
                const Divider(height: 24),
                Text(
                  l10n.molecularProperties,
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 12),
                Text(
                  '${l10n.formula}: '
                  '${molecule.properties.formattedFormula(l10n)}',
                ),
                const SizedBox(height: 8),
                Text(
                  '${l10n.molecularWeight}: '
                  '${molecule.properties.formattedMolecularWeight(l10n)}',
                ),
                const Divider(height: 24),
                Text(l10n.mechanismsTitle, style: theme.textTheme.titleSmall),
                const SizedBox(height: 12),
                if (mechanismsState is MoleculeMechanismsLoading)
                  const Center(child: CircularProgressIndicator())
                else if (mechanismsState case MoleculeMechanismsFailure(
                  :final error,
                ))
                  LoadErrorView(
                    error: error,
                    onRetry: context
                        .read<MoleculeDetailCubit>()
                        .retryMechanisms,
                  )
                else if (mechanismsState case MoleculeMechanismsLoaded(
                  :final mechanisms,
                )) ...[
                  if (mechanisms.isEmpty)
                    Text(l10n.noMechanisms)
                  else
                    for (final mechanism in mechanisms)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(mechanism.description.orUnavailable(l10n)),
                        subtitle: Text(
                          '${l10n.mechanismId}: ${mechanism.id}\n'
                          '${l10n.target}: ${mechanism.targetName.orUnavailable(l10n)}',
                        ),
                        trailing: Tooltip(
                          message: l10n.openMechanism,
                          child: const Icon(Icons.chevron_right),
                        ),
                        onTap: () => context.push(
                          AppRoutes.mechanism(molecule.id, mechanism.id),
                        ),
                      ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
