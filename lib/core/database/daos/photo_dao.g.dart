// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'photo_dao.dart';

// ignore_for_file: type=lint
mixin _$PhotoDaoMixin on DatabaseAccessor<AppDatabase> {
  PhotoPoints get photoPoints => attachedDatabase.photoPoints;
  Selectable<PhotoPointRow> allPhotoPoints() {
    return customSelect(
      'SELECT * FROM photo_points ORDER BY captured_at DESC, number DESC',
      variables: [],
      readsFrom: {this.photoPoints},
    ).asyncMap(this.photoPoints.mapFromRow);
  }

  Selectable<PhotoPointRow> photoPointById(String id) {
    return customSelect(
      'SELECT * FROM photo_points WHERE id = ?1',
      variables: [Variable<String>(id)],
      readsFrom: {this.photoPoints},
    ).asyncMap(this.photoPoints.mapFromRow);
  }

  Selectable<String> photoFileNames() {
    return customSelect(
      'SELECT file_name FROM photo_points',
      variables: [],
      readsFrom: {this.photoPoints},
    ).map((QueryRow row) => row.read<String>('file_name'));
  }

  Selectable<int> nextPhotoNumber() {
    return customSelect(
      'SELECT coalesce(max(number), 0) + 1 AS _c0 FROM photo_points',
      variables: [],
      readsFrom: {this.photoPoints},
    ).map((QueryRow row) => row.read<int>('_c0'));
  }

  Future<int> renamePhotoById(String name, int updatedAt, String id) {
    return customUpdate(
      'UPDATE photo_points SET name = ?1, updated_at = max(created_at, ?2) WHERE id = ?3',
      variables: [
        Variable<String>(name),
        Variable<int>(updatedAt),
        Variable<String>(id),
      ],
      updates: {this.photoPoints},
      updateKind: UpdateKind.update,
    );
  }
}
