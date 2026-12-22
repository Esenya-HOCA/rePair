import 'package:flutter/material.dart';
import 'package:repair/features/repair_requests/domain/talep_taslagi.dart';

class TalepTaslagiEkrani extends StatefulWidget {
  const TalepTaslagiEkrani({super.key});

  @override
  State<TalepTaslagiEkrani> createState() => _TalepTaslagiDurumu();
}

class _TalepTaslagiDurumu extends State<TalepTaslagiEkrani> {
  final _formAnahtari = GlobalKey<FormState>();
  final _baslikDenetleyicisi = TextEditingController();
  final _aciklamaDenetleyicisi = TextEditingController();
  TalepTaslagi? _ozet;

  @override
  void dispose() {
    _baslikDenetleyicisi.dispose();
    _aciklamaDenetleyicisi.dispose();
    super.dispose();
  }

  void _ozetiGoster() {
    if (!_formAnahtari.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _ozet = TalepTaslagi(
        baslik: _baslikDenetleyicisi.text.trim(),
        aciklama: _aciklamaDenetleyicisi.text.trim(),
      );
    });
  }

  @override
  Widget build(BuildContext baglam) => Scaffold(
        appBar: AppBar(title: const Text('Talep taslağı')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Form(
              key: _formAnahtari,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Icon(Icons.build_outlined,
                      size: 40, color: Theme.of(baglam).colorScheme.primary),
                  const SizedBox(height: 12),
                  Text('Arıza bilgileri',
                      style: Theme.of(baglam).textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  const Text(
                      'Bilgileri girip taslak özetini inceleyebilirsiniz. '
                      'Bu ekran henüz sunucuya talep göndermez.'),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _baslikDenetleyicisi,
                    decoration:
                        const InputDecoration(labelText: 'Talep başlığı'),
                    validator: TalepTaslagi.baslikHatasi,
                    maxLength: 100,
                    onChanged: (_) => _ozetiTemizle(),
                  ),
                  TextFormField(
                    controller: _aciklamaDenetleyicisi,
                    decoration:
                        const InputDecoration(labelText: 'Arıza açıklaması'),
                    validator: TalepTaslagi.aciklamaHatasi,
                    maxLength: 3000,
                    minLines: 4,
                    maxLines: 8,
                    onChanged: (_) => _ozetiTemizle(),
                  ),
                  FilledButton.icon(
                    onPressed: _ozetiGoster,
                    icon: const Icon(Icons.description_outlined),
                    label: const Text('Özeti göster'),
                  ),
                  if (_ozet case final ozet?) ...[
                    const SizedBox(height: 20),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(ozet.baslik,
                                style: Theme.of(baglam).textTheme.titleLarge),
                            const SizedBox(height: 8),
                            Text(ozet.aciklama),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );

  void _ozetiTemizle() {
    if (_ozet != null) setState(() => _ozet = null);
  }
}
