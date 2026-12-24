import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repair/features/catalog/presentation/katalog_ekranlari.dart';

void main() {
  testWidgets('ana ekran ortak temayla açılır', (testci) async {
    await testci.pumpWidget(const MaterialApp(home: KesifAnaEkrani()));
    expect(find.text('RePair'), findsOneWidget);
    expect(find.text('Onarım dünyanı keşfet'), findsOneWidget);
  });
}

