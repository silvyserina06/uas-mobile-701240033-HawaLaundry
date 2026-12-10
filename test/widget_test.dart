
import 'package:flutter_test/flutter_test.dart';
import 'package:apk_hawalaundry/main.dart';

void main() {
  testWidgets('Aplikasi HawaLaundry berhasil dibuka',
      (WidgetTester tester) async {
    await tester.pumpWidget(const HawaLaundryApp());

    expect(find.text('HawaLaundry'), findsOneWidget);
    expect(
      find.text('Selamat Datang di HawaLaundry!'),
      findsOneWidget,
    );
  });
}
