# ADR-012: Offset trigonometri dengan batas sudut

**Status:** Pending Validation. Belum disetujui.

**Catatan Phase 11:** sebagai keputusan implementasi sementara, alternatif 2 diterapkan: sudut 8,5° sampai 80° dan jarak paling jauh 10 m, dengan peringatan di bawah 15° dan di atas 5 m. Arahnya dikoreksi dengan deklinasi dan konvergensi. Sensor Android memakai utara magnetik. Validasi lapangan belum dilakukan. Lihat [Estimasi Objek](../offset-geotagging.md).

## Permasalahan

Bagaimana posisi objek dihitung, dan kapan bidikan ditolak?

## Konteks

04.03 menulis rentang 0,1–100 m. Azimut ponsel dapat meleset 1°–90°, pitch beberapa derajat [P-14].

## Alternatif solusi

1. **Terima sampai 100 m**
2. **Batasi sudut depresi**
3. **Simpan posisi HP dan catatan arah saja**

## Cara kerja setiap alternatif

1. **Terima sampai 100 m.** Semua hasil rumus dipakai.
2. **Batasi sudut depresi.** Bidikan terlalu mendatar ditolak.
3. **Simpan posisi HP dan catatan arah saja.** Sasaran tidak dihitung.

## Kelebihan dan kekurangan

| # | Kelebihan | Kekurangan |
|---|---|---|
| 1 | Sesuai teks desain | Galat 0,5° mengubah 100 m menjadi 239 m |
| 2 | Galat jarak terkendali | Objek jauh tidak dapat direkam |
| 3 | Tidak ada koordinat semu | FR-01.3 tidak terpenuhi |

## Trade-off

Jangkauan ditukar dengan keyakinan. Pada tinggi 1,5 m, sudut 8,5° setara 10 m.

## Rekomendasi

Alternatif 2, dengan batas **awal** 8,5° dan azimut dikoreksi ke utara sebenarnya.

## Alasan rekomendasi

Memenuhi FR sekaligus menolak hasil yang jelas tidak dapat dipercaya.

## Risiko

Batas 8,5° mungkin terlalu longgar: pitch meleset 2° sudah mengubah 10 m menjadi 13 m. Galat azimut tidak dibatasi oleh aturan sudut. Beda tinggi tanah tidak terdeteksi.

## Hal yang perlu divalidasi

- Sebaran pitch dan azimut di HP uji (T-51, T-52)
- Batas akhir setelah uji
- Penyesuaian teks 04.03
- Utara magnetik atau sebenarnya pada sensor

## Referensi

[P-14], [P-15], [P-16]. Rincian di [references.md](../references.md).
