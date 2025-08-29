import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/idea_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/home_screen.dart';
import 'screens/idea_listing_screen.dart';
import 'screens/idea_submission_screen.dart';
import 'screens/leaderboard_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => IdeaProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProv, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Startup Pitch & Voting',
          themeMode: themeProv.themeMode,
          theme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: Colors.deepPurple,
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFF6F7FB),
            appBarTheme: const AppBarTheme(elevation: 0, centerTitle: true),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorSchemeSeed: Colors.deepPurple,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF0F1115),
            appBarTheme: const AppBarTheme(elevation: 0, centerTitle: true),
          ),
          initialRoute: '/',
          routes: {
            '/': (context) => const HomeScreen(),
            '/submit': (context) => const SubmitIdeaScreen(),
            '/ideas': (context) => const IdeaListingScreen(),
            '/leaderboard': (context) => const LeaderboardScreen(),
          },
        );
      },
    );
  }
}
