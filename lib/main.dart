
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/pelanggan_providers.dart';
import 'providers/pesanan_provider.dart';
import 'providers/pembayaran_provider.dart';
import 'providers/pengeluaran_provider.dart';

import 'package:intl/date_symbol_data_local.dart';
import 'screens/main_navigation_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id_ID', null);

  runApp(const HawaLaundryApp());
}

class HawaLaundryApp extends StatelessWidget {
  const HawaLaundryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => PelangganProvider()..loadPelanggan(),
        ),
        ChangeNotifierProvider(
          create: (_) => PesananProvider()..loadPesanan(),
        ),
        ChangeNotifierProvider(
          create: (_) => PembayaranProvider()..loadPembayaran(),
        ),
        ChangeNotifierProvider(
          create: (_) => PengeluaranProvider()..loadPengeluaran(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'HawaLaundry',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFE91E63),
            primary: const Color(0xFFE91E63),
            secondary: const Color(0xFFFF80AB),
            surface: Colors.white,
          ),
          scaffoldBackgroundColor: const Color(0xFFFFF5F8),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFFE91E63),
            foregroundColor: Colors.white,
            centerTitle: false,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE91E63),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
       home: const MainNavigationScreen(),
      ),
    );
  }
}
