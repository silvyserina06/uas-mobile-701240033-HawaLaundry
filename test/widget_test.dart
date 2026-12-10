
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:apk_hawalaundry/main.dart';

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    await initializeDateFormatting('id_ID', null);
  });

  testWidgets('Aplikasi HawaLaundry berhasil dibuka',
      (WidgetTester tester) async {
    await tester.pumpWidget(const HawaLaundryApp());

    // Beri waktu untuk proses awal aplikasi.
    await tester.pump(const Duration(seconds: 2));

    expect(find.text('HawaLaundry'), findsOneWidget);
    expect(find.text('Selamat Datang!'), findsOneWidget);
  });
}
