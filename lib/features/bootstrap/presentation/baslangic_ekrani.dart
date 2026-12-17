import 'package:flutter/material.dart';
import 'package:repair/core/firebase/firebase_hizmetleri.dart';
import 'package:repair/shared/widgets/hata_gorunumu.dart';

class BaslangicEkrani extends StatelessWidget {
  const BaslangicEkrani({super.key});

  @override
  Widget build(BuildContext baglam) => Scaffold(
        appBar: AppBar(title: const Text('RePair')),
        body: !FirebaseHizmetleri.benzeticilerKullanilmali ||
                !FirebaseHizmetleri.baslatildiMi
            ? const Center(child: Text('RePair altyapısı hazır'))
            : FutureBuilder<void>(
                future: FirebaseHizmetleri.baglantilariDogrula(),
                builder: (baglam, anlikGoruntu) {
                  if (anlikGoruntu.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (anlikGoruntu.hasError) {
                    return HataGorunumu(
                      mesaj: 'Firebase yapılandırması tamamlanmamış.',
                      yenidenDene: () => (baglam as Element).markNeedsBuild(),
                    );
                  }
                  return const Center(
                    child: Text('RePair altyapısı hazır',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w600)),
                  );
                },
              ),
      );
}
