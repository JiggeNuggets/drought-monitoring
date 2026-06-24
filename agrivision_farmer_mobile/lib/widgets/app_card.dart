import 'package:flutter/material.dart';
import 'package:agrivision_farmer_mobile/widgets/design_system.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    required this.child,
    this.padding = const EdgeInsets.all(20),
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return ProfessionalCard(padding: padding, child: child);
  }
}
