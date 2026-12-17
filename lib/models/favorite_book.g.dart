// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'favorite_book.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class FavoriteBookAdapter extends TypeAdapter<FavoriteBook> {
  @override
  final int typeId = 1;

  @override
  FavoriteBook read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return FavoriteBook(
      id: fields[0] as String,
      judul: fields[1] as String,
      penerbit: fields[2] as String,
      harga: fields[3] as int,
    );
  }

  @override
  void write(BinaryWriter writer, FavoriteBook obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.judul)
      ..writeByte(2)
      ..write(obj.penerbit)
      ..writeByte(3)
      ..write(obj.harga);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FavoriteBookAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
