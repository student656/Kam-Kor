import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'utils/app_strings.dart';

final languageNotifier = ValueNotifier<bool>(false); 

void main() {
  runApp(const KamkorApp());
}

class KamkorApp extends StatelessWidget {
  const KamkorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: languageNotifier,
      builder: (context, isKyrgyz, _) {
        AppStrings.isKyrgyz = isKyrgyz;
        return MaterialApp(
          title: 'KamKor',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF4A3FBA),
            ),
            useMaterial3: true,
          ),
          home: const HomeScreen(),
        );
      },
    );
  }
}