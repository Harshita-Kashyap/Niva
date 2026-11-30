import 'package:flutter/material.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.label, {super.key});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(label.toUpperCase(), style: Theme.of(context).textTheme.labelLarge);
  }
}
