// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parcel_dao.dart';

// ignore_for_file: type=lint
mixin _$ParcelDaoMixin on DatabaseAccessor<AppDatabase> {
  Parcels get parcels => attachedDatabase.parcels;
  PhotoPoints get photoPoints => attachedDatabase.photoPoints;
  ParcelVertices get parcelVertices => attachedDatabase.parcelVertices;
  ParcelPhotos get parcelPhotos => attachedDatabase.parcelPhotos;
  Selectable<ParcelSummaryRow> parcelSummaries() {
    return customSelect(
      'SELECT"parcels"."id" AS "nested_0.id", "parcels"."name" AS "nested_0.name", "parcels"."method" AS "nested_0.method", "parcels"."epsg" AS "nested_0.epsg", "parcels"."area_m2" AS "nested_0.area_m2", "parcels"."perimeter_m" AS "nested_0.perimeter_m", "parcels"."calc_version" AS "nested_0.calc_version", "parcels"."created_at" AS "nested_0.created_at", "parcels"."updated_at" AS "nested_0.updated_at", (SELECT count(*) FROM parcel_vertices WHERE parcel_vertices.parcel_id = parcels.id) AS vertex_count FROM parcels ORDER BY parcels.created_at DESC, parcels.id DESC',
      variables: [],
      readsFrom: {this.parcelVertices, this.parcels},
    ).asyncMap(
      (QueryRow row) async => ParcelSummaryRow(
        parcels: await this.parcels.mapFromRow(row, tablePrefix: 'nested_0'),
        vertexCount: row.read<int>('vertex_count'),
      ),
    );
  }

  Selectable<ParcelVertexJoin> parcelOutlines() {
    return customSelect(
      'SELECT"parcels"."id" AS "nested_0.id", "parcels"."name" AS "nested_0.name", "parcels"."method" AS "nested_0.method", "parcels"."epsg" AS "nested_0.epsg", "parcels"."area_m2" AS "nested_0.area_m2", "parcels"."perimeter_m" AS "nested_0.perimeter_m", "parcels"."calc_version" AS "nested_0.calc_version", "parcels"."created_at" AS "nested_0.created_at", "parcels"."updated_at" AS "nested_0.updated_at","parcel_vertices"."parcel_id" AS "nested_1.parcel_id", "parcel_vertices"."sequence" AS "nested_1.sequence", "parcel_vertices"."latitude" AS "nested_1.latitude", "parcel_vertices"."longitude" AS "nested_1.longitude", "parcel_vertices"."source_type" AS "nested_1.source_type", "parcel_vertices"."source_photo_id" AS "nested_1.source_photo_id", "parcel_vertices"."source_method" AS "nested_1.source_method", "parcel_vertices"."source_accuracy_m" AS "nested_1.source_accuracy_m", "parcel_vertices"."source_captured_at" AS "nested_1.source_captured_at" FROM parcels LEFT JOIN parcel_vertices ON parcel_vertices.parcel_id = parcels.id ORDER BY parcels.created_at DESC, parcels.id DESC, parcel_vertices.sequence',
      variables: [],
      readsFrom: {this.parcels, this.parcelVertices},
    ).asyncMap(
      (QueryRow row) async => ParcelVertexJoin(
        parcels: await this.parcels.mapFromRow(row, tablePrefix: 'nested_0'),
        parcelVertices: await this.parcelVertices.mapFromRowOrNull(
          row,
          tablePrefix: 'nested_1',
        ),
      ),
    );
  }

  Selectable<ParcelVertexJoin> parcelOutlineById(String id) {
    return customSelect(
      'SELECT"parcels"."id" AS "nested_0.id", "parcels"."name" AS "nested_0.name", "parcels"."method" AS "nested_0.method", "parcels"."epsg" AS "nested_0.epsg", "parcels"."area_m2" AS "nested_0.area_m2", "parcels"."perimeter_m" AS "nested_0.perimeter_m", "parcels"."calc_version" AS "nested_0.calc_version", "parcels"."created_at" AS "nested_0.created_at", "parcels"."updated_at" AS "nested_0.updated_at","parcel_vertices"."parcel_id" AS "nested_1.parcel_id", "parcel_vertices"."sequence" AS "nested_1.sequence", "parcel_vertices"."latitude" AS "nested_1.latitude", "parcel_vertices"."longitude" AS "nested_1.longitude", "parcel_vertices"."source_type" AS "nested_1.source_type", "parcel_vertices"."source_photo_id" AS "nested_1.source_photo_id", "parcel_vertices"."source_method" AS "nested_1.source_method", "parcel_vertices"."source_accuracy_m" AS "nested_1.source_accuracy_m", "parcel_vertices"."source_captured_at" AS "nested_1.source_captured_at" FROM parcels LEFT JOIN parcel_vertices ON parcel_vertices.parcel_id = parcels.id WHERE parcels.id = ?1 ORDER BY parcel_vertices.sequence',
      variables: [Variable<String>(id)],
      readsFrom: {this.parcels, this.parcelVertices},
    ).asyncMap(
      (QueryRow row) async => ParcelVertexJoin(
        parcels: await this.parcels.mapFromRow(row, tablePrefix: 'nested_0'),
        parcelVertices: await this.parcelVertices.mapFromRowOrNull(
          row,
          tablePrefix: 'nested_1',
        ),
      ),
    );
  }

  Selectable<String> photoIdsIn(List<String> ids) {
    var $arrayStartIndex = 1;
    final expandedids = $expandVar($arrayStartIndex, ids.length);
    $arrayStartIndex += ids.length;
    return customSelect(
      'SELECT id FROM photo_points WHERE id IN ($expandedids)',
      variables: [for (var $ in ids) Variable<String>($)],
      readsFrom: {this.photoPoints},
    ).map((QueryRow row) => row.read<String>('id'));
  }

  Future<int> renameParcelById(String name, int updatedAt, String id) {
    return customUpdate(
      'UPDATE parcels SET name = ?1, updated_at = max(created_at, ?2) WHERE id = ?3',
      variables: [
        Variable<String>(name),
        Variable<int>(updatedAt),
        Variable<String>(id),
      ],
      updates: {this.parcels},
      updateKind: UpdateKind.update,
    );
  }

  Selectable<PhotoPointRow> parcelDocumentation(String parcelId) {
    return customSelect(
      'SELECT photo_points.* FROM parcel_photos INNER JOIN photo_points ON photo_points.id = parcel_photos.photo_id WHERE parcel_photos.parcel_id = ?1 ORDER BY photo_points.captured_at DESC, photo_points.number DESC',
      variables: [Variable<String>(parcelId)],
      readsFrom: {this.parcelPhotos, this.photoPoints},
    ).asyncMap(this.photoPoints.mapFromRow);
  }
}

class ParcelSummaryRow {
  final ParcelRow parcels;
  final int vertexCount;
  ParcelSummaryRow({required this.parcels, required this.vertexCount});
}

class ParcelVertexJoin {
  final ParcelRow parcels;
  final ParcelVertexRow? parcelVertices;
  ParcelVertexJoin({required this.parcels, this.parcelVertices});
}
