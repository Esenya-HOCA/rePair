import 'package:flutter/material.dart';

class HataGorunumu extends StatelessWidget {
  const HataGorunumu({required this.mesaj, this.yenidenDene, super.key});
  final String mesaj;
  final VoidCallback? yenidenDene;

  @override
  Widget build(BuildContext baglam) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(mesaj, textAlign: TextAlign.center),
            if (yenidenDene != null) ...[
              const SizedBox(height: 12),
              TextButton(
                onPressed: yenidenDene,
                child: const Text('Yeniden dene'),
              ),
            ],
          ]),
        ),
      );
}
