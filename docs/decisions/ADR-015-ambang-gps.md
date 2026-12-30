# ADR-015: Akurasi buruk memberi peringatan

**Status:** Pending Validation. Bahan diskusi, belum disetujui dan belum diterapkan.

**Catatan Phase 07:** sebagai keputusan implementasi sementara, posisi berumur di atas 5 detik ditolak, dan akurasi di atas 20 m hanya diperingatkan. Lihat [Kamera dan lokasi](../camera-and-location.md). Keputusan ini masih menunggu persetujuan.

**Catatan Phase 11:** Estimasi Objek memakai aturan yang sama, dan mencatat peringatannya pada foto. Status tidak berubah.

## Permasalahan

Apa yang dilakukan saat akurasi GPS buruk?

## Konteks

27.03 menyebut ambang 5 m. Ponsel di langit terbuka sendiri sekitar 4,9 m [P-12].

## Alternatif solusi

1. **Blokir di atas 5 m**
2. **Peringatkan, boleh lanjut**
3. **Tanpa ambang**

## Cara kerja setiap alternatif

1. **Blokir di atas 5 m.** Rana nonaktif sampai membaik.
2. **Peringatkan, boleh lanjut.** Pengguna diberi tahu dan mengonfirmasi.
3. **Tanpa ambang.** Akurasi hanya ditampilkan.

## Kelebihan dan kekurangan

| # | Kelebihan | Kekurangan |
|---|---|---|
| 1 | Data buruk tidak masuk | Pengguna dapat terjebak di bawah pohon |
| 2 | Bukti tetap terekam | Data buruk dapat masuk, tetapi terlihat |
| 3 | Paling sederhana | Mudah diabaikan |

## Trade-off

Mutu data ditukar dengan kelancaran kerja.

## Rekomendasi

Alternatif 2.

## Alasan rekomendasi

Ambang 5 m hampir sama dengan kemampuan wajar ponsel, sehingga pemblokiran akan sering terjadi.

## Risiko

Peringatan yang terlalu sering akan diabaikan.

## Hal yang perlu divalidasi

- Nilai ambang setelah T-50
- Apakah 27.03 halaman penuh atau pesan di kamera

## Referensi

[P-10], [P-12], [P-13]. Rincian di [references.md](../references.md).
