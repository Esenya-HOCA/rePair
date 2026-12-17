import 'package:flutter/material.dart';

class UygulamaGirdisi extends StatelessWidget {
  const UygulamaGirdisi({
    required this.denetleyici,
    required this.etiket,
    this.dogrulayici,
    this.klavyeTuru,
    super.key,
  });
  final TextEditingController denetleyici;
  final String etiket;
  final String? Function(String?)? dogrulayici;
  final TextInputType? klavyeTuru;

  @override
  Widget build(BuildContext baglam) => TextFormField(
        controller: denetleyici,
        validator: dogrulayici,
        keyboardType: klavyeTuru,
        decoration: InputDecoration(labelText: etiket),
      );
}
