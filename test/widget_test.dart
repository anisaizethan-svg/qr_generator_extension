import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:qr_generator_extension/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

Finder get _qrPaint => find.descendant(
  of: find.byType(QrImageView),
  matching: find.byWidgetPredicate(
    (widget) => widget is CustomPaint && widget.painter is QrPainter,
  ),
);

Future<SharedPreferences> _openPopup(
  WidgetTester tester, {
  String? savedText,
}) async {
  await tester.binding.setSurfaceSize(const Size(320, 400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  SharedPreferences.setMockInitialValues({'qrText': ?savedText});
  final preferences = await SharedPreferences.getInstance();
  await tester.pumpWidget(App(preferences: preferences));
  return preferences;
}

void main() {
  testWidgets('shows a demonstration QR with an empty field', (tester) async {
    await _openPopup(tester);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
    expect(_qrPaint, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('regenerates the QR and saves each edit', (tester) async {
    final preferences = await _openPopup(tester);
    for (final value in [
      'test',
      'Hello World',
      'https://google.com',
      'https://github.com',
      'Привет, мир!',
      'Сәлем, Қазақстан!',
      'long text ' * 100,
      '',
    ]) {
      final previousPainter = tester.widget<CustomPaint>(_qrPaint).painter;
      await tester.enterText(find.byType(TextField), value);
      await tester.pump();
      expect(
        tester.widget<CustomPaint>(_qrPaint).painter,
        isNot(same(previousPainter)),
      );
      await preferences.reload();
      expect(preferences.getString('qrText'), value);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('restores the saved text and paints its QR', (tester) async {
    await _openPopup(tester, savedText: 'https://github.com');
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'https://github.com',
    );
    expect(_qrPaint, findsOneWidget);
  });

  testWidgets('recovers after input exceeds QR capacity', (tester) async {
    await _openPopup(tester);
    await tester.enterText(find.byType(TextField), 'ә' * 2000);
    await tester.pump();
    expect(find.text('Text is too long for a QR code.'), findsOneWidget);
    expect(_qrPaint, findsNothing);
    await tester.enterText(find.byType(TextField), 'test');
    await tester.pump();
    expect(_qrPaint, findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
