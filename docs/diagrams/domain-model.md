# Diagram domain

## Model domain

```mermaid
flowchart LR
  PP["PhotoPoint<br/>bukti lapangan"] -->|"disalin menjadi"| V["Vertex<br/>sudut bidang"]
  PC["Parcel<br/>bidang tanah"] -->|"terdiri dari 3+"| V
  PP -->|"mendokumentasikan"| PC
  PP -->|"punya"| DP["DevicePosition"]
  PP -->|"kadang punya"| OM["OffsetMeasurement"]
  PC -->|"dihitung menjadi"| MR["MeasurementResult"]
  PC -->|"memakai satu"| Z["Tm3Zone"]
```

## Class diagram

```mermaid
classDiagram
  class PhotoPoint {
    +String id
    +String name
    +DateTime capturedAt
    +DevicePosition device
    +OffsetMeasurement offset
    +String fileName
    +usedCoordinate() GeoCoordinate
  }
  class DevicePosition {
    +GeoCoordinate coordinate
    +double accuracyM
    +DateTime fixTime
    +bool isMocked
  }
  class OffsetMeasurement {
    +double cameraHeightM
    +SensorOrientation orientation
    +double distanceM
    +GeoCoordinate target
  }
  class SensorOrientation {
    +double azimuthMagnetic
    +double declination
    +double depression
    +double roll
  }
  class Parcel {
    +String id
    +String name
    +ParcelMethod method
    +Tm3Zone zone
    +List~Vertex~ vertices
    +rename(String) Parcel
  }
  class Vertex {
    +int order
    +GeoCoordinate coordinate
    +VertexSource source
    +String sourcePhotoId
    +double accuracyM
  }
  class MeasurementResult {
    +double areaM2
    +double perimeterM
    +List~double~ sideLengths
    +GeoCoordinate center
  }
  class Tm3Zone {
    +int epsg
    +String label
    +double centralMeridian
  }
  class GeoCoordinate {
    +double lat
    +double lon
  }
  PhotoPoint *-- DevicePosition
  PhotoPoint *-- OffsetMeasurement
  OffsetMeasurement *-- SensorOrientation
  Parcel *-- Vertex
  Parcel --> Tm3Zone
  Parcel ..> MeasurementResult
  Vertex *-- GeoCoordinate
  Vertex ..> PhotoPoint
```

`offset`, `sourcePhotoId`, dan `accuracyM` boleh kosong.

## Relasi

```mermaid
erDiagram
  PHOTO_POINT ||--o{ VERTEX : "sumber opsional"
  PARCEL ||--|{ VERTEX : memiliki
  PARCEL }o--o{ PHOTO_POINT : "didokumentasikan oleh"
```

## Siklus hidup titik foto

```mermaid
stateDiagram-v2
  [*] --> BerkasDitulis: jepret
  BerkasDitulis --> Tersimpan: data masuk DB
  BerkasDitulis --> [*]: gagal, berkas dihapus
  Tersimpan --> DipakaiBidang: menjadi sudut atau dokumentasi
  DipakaiBidang --> Tersimpan: bidang dihapus
  Tersimpan --> [*]: titik dihapus
  DipakaiBidang --> [*]: titik dihapus, sudut tetap
```

## Siklus hidup bidang

```mermaid
stateDiagram-v2
  [*] --> Sketsa
  Sketsa --> Sketsa: tambah, geser, urungkan
  Sketsa --> [*]: dibatalkan
  Sketsa --> Tersimpan: lolos validasi dan diberi nama
  Tersimpan --> Tersimpan: ganti nama
  Tersimpan --> [*]: dihapus, foto tetap
```
