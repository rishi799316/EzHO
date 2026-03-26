import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'providers/app_state.dart';
import 'services/firestore_learning_repository.dart';
import 'services/mock_learning_repository.dart';
import 'theme/app_theme.dart';
import 'screens/auth/auth_wrapper.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const GamifiedLearningApp());
}

class GamifiedLearningApp extends StatelessWidget {
  const GamifiedLearningApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AppState(
        FirestoreLearningRepository(
          fallback: MockLearningRepository(),
        ),
      ),
      child: MaterialApp(
        title: 'Gamified Learning',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.gameTheme,
        home: const AuthWrapper(),
      ),
    );
  }
}
