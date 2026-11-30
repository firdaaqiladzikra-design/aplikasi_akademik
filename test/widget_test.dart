
 // ignore_for_file: deprecated_member_use

import 'package:flutter_test/flutter_test.dart';
import 'package:aplikasi_akademik/main.dart';

void main() {
  testWidgets('Aplikasi Akademik berhasil ditampilkan', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.pumpAndSettle();

    expect(find.text('ACADEMIC'), findsOneWidget);
  });
}
