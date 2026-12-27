import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:money_tracker_app/auth/presentation/widgets/auth_gate.dart';
import 'package:provider/provider.dart';
import 'package:money_tracker_app/auth/presentation/provider/auth_provider.dart';

import 'package:money_tracker_app/core/theme/app_theme.dart';
import 'package:money_tracker_app/core/theme/theme_provider.dart';
import 'package:money_tracker_app/injection_container.dart' as di;
import 'package:money_tracker_app/transaction/presentation/providers/transaction_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");

  await di.init();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => di.sl<TransactionProvider>()),
        ChangeNotifierProvider(create: (_) => di.sl<AuthProvider>()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) => MaterialApp(
          title: "BukuBiruKu",
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProvider.themeMode,
          home: const AuthGate(),
        ),
      ),
    );
  }
}
