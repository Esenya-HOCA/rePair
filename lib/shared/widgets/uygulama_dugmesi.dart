import 'package:flutter/material.dart';

class UygulamaDugmesi extends StatelessWidget {
  const UygulamaDugmesi({
    required this.etiket,
    required this.basildiginda,
    this.yukleniyor = false,
    super.key,
  });
  final String etiket;
  final VoidCallback? basildiginda;
  final bool yukleniyor;

  @override
  Widget build(BuildContext baglam) => ElevatedButton(
        onPressed: yukleniyor ? null : basildiginda,
        child: yukleniyor
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(etiket),
      );
}
