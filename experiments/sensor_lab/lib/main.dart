import 'package:flutter/material.dart';

import 'lab_page.dart';

// Alat uji ini terpisah dari GeoMetric dan tidak menyentuh datanya.
void main() => runApp(
  MaterialApp(
    title: 'Uji Sensor',
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(),
    home: const LabPage(),
  ),
);
