# ADR-008: Vertex menyimpan salinan koordinat

**Status:** Proposed. Belum disetujui.

**Catatan Phase 06:** `parcel_vertices` sudah menyimpan koordinatnya sendiri. Referensi foto belum dibuat karena bidang dari titik foto belum ada. Keputusan ini masih menunggu persetujuan.

**Catatan Phase 08:** sebagai keputusan implementasi sementara, koordinat disalin saat titik foto dipilih, dan `source_photo_id` dikosongkan saat fotonya dihapus. Lihat [Bidang dari titik foto](../photo-polygon-digitization.md).

## Permasalahan

Bagaimana bidang bertahan saat foto sumbernya dihapus?

## Konteks

19.08 menulis "Koordinat bidang sudah disalin". Brief dan spesifikasi meminta geometri bidang tidak berubah.

## Alternatif solusi

1. **Sudut menunjuk foto**
2. **Sudut menyalin koordinat, referensi opsional**
3. **Foto tidak boleh dihapus bila dipakai**

## Cara kerja setiap alternatif

1. **Sudut menunjuk foto.** Koordinat dibaca dari foto setiap kali.
2. **Sudut menyalin koordinat, referensi opsional.** Koordinat disalin saat bidang disimpan. Tautan foto boleh kosong.
3. **Foto tidak boleh dihapus bila dipakai.** Penghapusan ditolak.

## Kelebihan dan kekurangan

| # | Kelebihan | Kekurangan |
|---|---|---|
| 1 | Tanpa data ganda | Bidang rusak saat foto dihapus |
| 2 | Bidang mandiri, asal tetap terlacak | Koordinat tersimpan dua kali |
| 3 | Hubungan selalu utuh | Bertentangan dengan 19.02 |

## Trade-off

Penggandaan data ditukar dengan kemandirian. Penggandaan ini disengaja, karena bidang adalah catatan keadaan saat disimpan.

## Rekomendasi

Alternatif 2.

## Alasan rekomendasi

Diminta sumber dan sudah dicoba dengan `ON DELETE SET NULL`.

## Risiko

Orang mengira perbaikan posisi foto akan memperbarui bidang.

## Hal yang perlu divalidasi

- Teks di aplikasi yang menjelaskan bahwa bidang tidak ikut berubah

## Referensi

[P-52]. Rincian di [references.md](../references.md).
