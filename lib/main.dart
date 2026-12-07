import 'package:flutter/material.dart';

import 'data/exercise_repository.dart';
import 'screens/home_screen.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GymGuideApp());
}

class GymGuideApp extends StatelessWidget {
  const GymGuideApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GymGuide',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: const _Startup(),
    );
  }
}

/// Splash shown while the exercise library loads.
class _Startup extends StatefulWidget {
  const _Startup();

  @override
  State<_Startup> createState() => _StartupState();
}

class _StartupState extends State<_Startup> {
  late final Future<void> _loading = Future.wait([
    ExerciseRepository.instance.load(),
    Future<void>.delayed(const Duration(milliseconds: 900)),
  ]);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _loading,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done &&
            !snapshot.hasError) {
          return const HomeScreen();
        }
        return Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.fitness_center,
                    size: 72, color: AppColors.accent),
                const SizedBox(height: 16),
                const Text('GymGuide',
                    style:
                        TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                const Text('Learn every exercise the right way',
                    style: TextStyle(color: AppColors.textMuted)),
                const SizedBox(height: 32),
                if (snapshot.hasError)
                  Text('Could not load exercises\n${snapshot.error}',
                      textAlign: TextAlign.center)
                else
                  const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
