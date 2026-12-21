import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'screens/login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await Hive.openBox('users');
  await Hive.openBox('session');
  await Hive.openBox('watchlist');

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: const CineLogApp(),
    ),
  );
}

class CineLogApp extends StatelessWidget {
  const CineLogApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CineLog',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.amber,
          brightness: Brightness.dark,
        ),
      ),
      home: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          if (auth.isLoggedIn) {
            // Geçici test ekranı (Bir sonraki adımda MainScreen olacak)
            return Scaffold(
              appBar: AppBar(
                title: Text('Hoş geldin, ${auth.currentUser}'),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.logout),
                    onPressed: () => auth.logout(),
                  ),
                ],
              ),
              body: const Center(child: Text('Giriş başarılı! Sıradaki adım: Keşfet & Listem')),
            );
          }
          return const LoginScreen();
        },
      ),
    );
  }
}