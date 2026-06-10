import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quickdrop/shared/app_router.dart';
import 'package:quickdrop/home_page.dart';

class QuickDropApp extends StatelessWidget {
  const QuickDropApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      child: MaterialApp(
        title: 'QuickDrop',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorSchemeSeed: Colors.indigo,
          useMaterial3: true,
          brightness: Brightness.light,
        ),
        darkTheme: ThemeData(
          colorSchemeSeed: Colors.indigo,
          useMaterial3: true,
          brightness: Brightness.dark,
        ),
        onGenerateRoute: AppRouter.generateRoute,
        home: const HomePage(),
      ),
    );
  }
}
