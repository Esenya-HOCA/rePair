import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:repair/app/uygulama.dart';

void main() {
  testWidgets('uygulama kabuğu yönlendirici ve ortak temayla açılır',
      (testci) async {
    await testci.pumpWidget(const ProviderScope(child: RePairUygulamasi()));
    await testci.pump();
    expect(find.text('RePair'), findsOneWidget);
  });
}
