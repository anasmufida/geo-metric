import 'package:flutter/material.dart';

// Beranda sementara, akan diganti dengan tampilan aslinya.
class HomePage extends StatelessWidget {
  // Constructor const agar Flutter bisa memakai ulang widget ini.
  const HomePage({super.key});

  // Menyusun tampilan halaman.
  @override
  Widget build(BuildContext context) {
    // Halaman kosong dengan satu teks di tengah.
    return const Scaffold(body: Center(child: Text('Beranda')));
  }
}
