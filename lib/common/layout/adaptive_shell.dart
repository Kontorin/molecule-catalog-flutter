import 'package:flutter/material.dart';

import '../../features/molecule/presentation/view/molecule_list_screen.dart';
import 'breakpoints.dart';

class AdaptiveShell extends StatelessWidget {
  const AdaptiveShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!Breakpoints.isExpanded(context)) return child;

    return Row(
      children: [
        const SizedBox(
          width: 420,
          child: ScaffoldMessenger(child: MoleculeListScreen()),
        ),
        const VerticalDivider(width: 1),
        Expanded(child: child),
      ],
    );
  }
}
