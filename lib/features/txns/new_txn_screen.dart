import 'package:flutter/material.dart';

import '../../core/widgets/placeholder_screen.dart';

class NewTxnScreen extends StatelessWidget {
  const NewTxnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      title: 'New Transaction',
      icon: Icons.add_circle_outline,
    );
  }
}
