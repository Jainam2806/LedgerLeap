import 'package:flutter/material.dart';

import '../../core/widgets/placeholder_screen.dart';

class PartiesScreen extends StatelessWidget {
  const PartiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'Parties',
      icon: Icons.people_outline,
    );
  }
}
