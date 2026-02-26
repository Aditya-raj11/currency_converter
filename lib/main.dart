import 'package:currency_convertor/currency_converter_material_page.dart';
import 'package:flutter/material.dart';

void main() {
//widget is  building block of userinterface UI

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: CurrencyConverterMaterialPage(),
    );
  }
}
