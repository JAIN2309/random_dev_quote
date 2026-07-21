import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'theme/app_theme.dart';
import 'viewmodels/quote_viewmodel.dart';
import 'views/home_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ChangeNotifierProvider(
      create: (_) => QuoteViewModel(),
      child: const RandomDevQuoteApp(),
    ),
  );
}

class RandomDevQuoteApp extends StatelessWidget {
  const RandomDevQuoteApp({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<QuoteViewModel>();

    return MaterialApp(
      title: 'DevQuote CLI & Web',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: viewModel.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: const HomeView(),
    );
  }
}
