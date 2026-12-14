import 'package:flutter/material.dart';

import '../../../../common/layout/breakpoints.dart';
import '../../../../l10n/app_localizations.dart';
import 'molecule_list_screen.dart';

class MoleculeHomeScreen extends StatelessWidget {
  const MoleculeHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Breakpoints.isExpanded(context)) return const MoleculeListScreen();

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(AppLocalizations.of(context)!.selectMolecule),
        ),
      ),
    );
  }
}
