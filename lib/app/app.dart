import 'package:flutter/material.dart';

import 'coast.dart';

const ivory = Color(0xfffcf9f6);
const burgundy = Color(0xff652e42);

class DugunPlanApp extends StatelessWidget {
  const DugunPlanApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'DüğünPlan',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: ivory,
      colorScheme: ColorScheme.fromSeed(seedColor: burgundy)
          .copyWith(primary: burgundy),
    ),
    home: const OpeningPage(),
  );
}

class OpeningPage extends StatelessWidget {
  const OpeningPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeSemantics(
                  child: SizedBox(
                    width: (MediaQuery.sizeOf(context).height * .32).clamp(
                      160,
                      252,
                    ),
                    child: const AspectRatio(
                      aspectRatio: 260 / 300,
                      child: CustomPaint(painter: Coast()),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Semantics(
                  header: true,
                  child: const Text(
                    'DüğünPlan',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'serif',
                      color: burgundy,
                      fontSize: 32,
                      height: 1.15,
                      letterSpacing: -.65,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const SizedBox(
                  width: 228,
                  child: Text(
                    'Düğün hazırlıklarını tek yerden planla.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.45,
                      color: Color(0xff282428),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
