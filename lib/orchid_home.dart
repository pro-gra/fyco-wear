import 'package:flutter/material.dart';
import 'widgets/fyco_hero_section.dart';

/// FYCO storefront home route. Commerce flows remain in the existing router.
class FycoOrchidHomeScreen extends StatelessWidget {
  const FycoOrchidHomeScreen({super.key});

  @override
  Widget build(BuildContext context) => const Scaffold(
        body: FycoHeroSection(),
      );
}
