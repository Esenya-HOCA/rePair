import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repair/features/repair_requests/domain/talep_taslagi.dart';
import 'package:repair/features/repair_requests/presentation/talep_taslagi_ekrani.dart';

void main() {
  test('başlık ve açıklama sınırları boşluklar temizlenerek değerlendirilir',
      () {
    expect(TalepTaslagi.baslikHatasi('  Arıza  '), isNull);
    expect(TalepTaslagi.baslikHatasi('Test'), isNotNull);
    expect(TalepTaslagi.baslikHatasi('a' * 100), isNull);
    expect(TalepTaslagi.baslikHatasi('a' * 101), isNotNull);
    expect(TalepTaslagi.aciklamaHatasi('a' * 20), isNull);
    expect(TalepTaslagi.aciklamaHatasi('a' * 19), isNotNull);
    expect(TalepTaslagi.aciklamaHatasi('a' * 3000), isNull);
    expect(TalepTaslagi.aciklamaHatasi('a' * 3001), isNotNull);
  });

  testWidgets('geçerli taslak özeti gösterilir ve düzenlenince temizlenir',
      (testci) async {
    await testci.pumpWidget(const MaterialApp(home: TalepTaslagiEkrani()));
    await testci.enterText(
        find.byType(TextFormField).first, 'Çamaşır makinesi');
    await testci.enterText(find.byType(TextFormField).last,
        'Makine çalışırken yüksek ses çıkarıyor.');
    await testci.ensureVisible(find.text('Özeti göster'));
    await testci.tap(find.text('Özeti göster'));
    await testci.pumpAndSettle();
    expect(
        find.descendant(
            of: find.byType(Card), matching: find.text('Çamaşır makinesi')),
        findsOneWidget);
    await testci.enterText(find.byType(TextFormField).first, 'Buzdolabı');
    await testci.pump();
    expect(find.text('Çamaşır makinesi'), findsNothing);
  });
}
