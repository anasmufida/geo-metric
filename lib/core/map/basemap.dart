// Peta dasar yang bisa dipilih beserta aturan penyedianya.
enum BasemapType {
  // Peta jalan dari komunitas OpenStreetMap.
  openStreetMap(
    label: 'Jalan (OpenStreetMap)',
    tileUrl: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    attribution: '© OpenStreetMap contributors',
    credit:
        'Data peta berasal dari kontributor OpenStreetMap dan tersedia '
        'dengan lisensi Open Database License (ODbL).',
    creditUrl: 'openstreetmap.org/copyright',
    maxZoom: 19,
  ),
  // Citra satelit dari Esri. Hanya bisa dipakai dengan kunci akun ArcGIS.
  esriWorldImagery(
    label: 'Satelit (Esri)',
    // Urutan Esri adalah z, y, x. Berbeda dengan OpenStreetMap.
    tileUrl:
        'https://ibasemaps-api.arcgis.com/arcgis/rest/services/'
        'World_Imagery/MapServer/tile/{z}/{y}/{x}?token={token}',
    attribution:
        'Powered by Esri. Sumber: Esri, Vantor, Earthstar Geographics, '
        'and the GIS User Community',
    credit:
        'Citra satelit disediakan oleh Esri, Vantor, Earthstar Geographics, '
        'dan GIS User Community.',
    creditUrl: 'esri.com',
    // Server punya tingkat 23, tetapi citra Pontianak hanya sampai 19.
    maxZoom: 19,
    needsKey: true,
  );

  // Peta yang ditawarkan ke pengguna, berurutan dari atas.
  // Citra Esri ditunda. Tambahkan di sini saat integrasinya dilanjutkan.
  static const offered = [openStreetMap];

  // Setiap peta dasar mengisi semua data ini.
  const BasemapType({
    required this.label,
    required this.tileUrl,
    required this.attribution,
    required this.credit,
    required this.creditUrl,
    required this.maxZoom,
    this.needsKey = false,
  });

  // Nama yang tampil di daftar pilihan.
  final String label;

  // Pola alamat gambar. Isi kurung diganti nomor zoom, kolom, dan baris.
  final String tileUrl;

  // Kredit yang wajib terlihat di atas peta.
  final String attribution;

  // Penjelasan sumber data saat kredit ditekan.
  final String credit;

  // Halaman ketentuan milik penyedia.
  final String creditUrl;

  // Batas perbesaran yang dipakai aplikasi.
  final double maxZoom;

  // Tanda penyedia mewajibkan kunci akun.
  final bool needsKey;

  // Periksa apakah peta boleh dipakai dengan kunci yang ada.
  bool isAvailable(String esriApiKey) => !needsKey || esriApiKey.isNotEmpty;

  // Alasan peta terkunci. Null jika bisa dipakai.
  String? unavailableReason(String esriApiKey) =>
      isAvailable(esriApiKey) ? null : 'Belum tersedia, perlu kunci ArcGIS';
}
