# Diagram arsitektur

## System context

```mermaid
flowchart LR
  U((Surveyor)) --> G["GeoMetric<br/>aplikasi Android"]
  SAT[/Satelit GNSS/] --> G
  T["Server tile<br/>OSM dan Esri"] --> G
  G --> SH["Aplikasi lain<br/>Drive, WhatsApp"]
  G --> GE["Google Earth, QGIS<br/>membuka KMZ"]
  G --> KM["Kimar PDF Maps<br/>memindai QR"]
```

Tidak ada server GeoMetric. Satu-satunya lalu lintas keluar otomatis adalah permintaan tile.

## Container

```mermaid
flowchart TD
  subgraph HP["Ponsel Android"]
    APP["Aplikasi Flutter"]
    DB[("SQLite")]
    FS[("Berkas foto dan ekspor")]
    PR[("Preferensi")]
    GAL[("Galeri")]
  end
  APP --> DB
  APP --> FS
  APP --> PR
  APP --> GAL
  APP --> TILE["Server tile"]
```

## Component

```mermaid
flowchart TD
  subgraph P["Presentation"]
    CP["CapturePage"]
    PD["ParcelDraft pages"]
    HI["HistoryPage"]
    RP["ReportPreviewPage"]
  end
  subgraph A["Application"]
    CC["CaptureController"]
    DC["ParcelDraftController"]
    EX["ExportParcel"]
  end
  subgraph D["Domain"]
    GS["geospatial"]
    PR["PhotoPointRepository"]
    PA["ParcelRepository"]
  end
  subgraph I["Infrastruktur"]
    SQ["Sqlite repositories"]
    LO["Lokasi dan orientasi"]
    PDF["PDF dan KMZ writer"]
  end
  CP --> CC
  PD --> DC
  RP --> EX
  HI --> PR
  HI --> PA
  CC --> PR
  CC --> GS
  DC --> GS
  DC --> PA
  EX --> PA
  EX --> GS
  SQ --> PR
  SQ --> PA
  CC -.-> LO
  EX -.-> PDF
```

Garis putus-putus berarti lewat kontrak.

## Sequence: simpan bidang dari titik foto

```mermaid
sequenceDiagram
  actor U as Pengguna
  participant V as ParcelFromPhotosPage
  participant C as ParcelDraftController
  participant G as geospatial
  participant R as ParcelRepository
  participant D as SQLite
  U->>V: ketuk pin 1, 2, 3, 4
  V->>C: toggle(photoId)
  C->>G: pilih zona, validasi, ukur
  G-->>C: sah, 9.598 m², 399,98 m
  C-->>V: state baru
  U->>V: Selesai, isi nama, Simpan
  V->>C: save(nama)
  C->>G: validasi ulang dan cari foto di dalam
  C->>R: save(parcel)
  R->>D: BEGIN, parcels, vertices, photos, COMMIT
  D-->>R: berhasil
  R-->>V: buka detail bidang
```

## Sequence: ekspor

```mermaid
sequenceDiagram
  actor U as Pengguna
  participant S as ExportSheet
  participant E as ExportParcel
  participant R as Repository
  participant F as Berkas
  U->>S: pilih PDF dan KMZ
  S->>E: run(parcelId, format)
  E->>R: baca bidang, sudut, foto
  E->>F: tulis berkas sementara
  alt berhasil
    E->>F: ganti nama menjadi final
    E-->>S: success(files)
  else gagal atau dibatalkan
    E->>F: hapus sementara
    E-->>S: failed atau cancelled
  end
```
