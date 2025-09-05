// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reader_theme.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ReaderThemeAdapter extends TypeAdapter<ReaderTheme> {
  @override
  final int typeId = 1;

  @override
  ReaderTheme read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ReaderTheme(
      id: fields[0] as String,
      name: fields[1] as String,
      displayName: fields[2] as String,
      isDark: fields[3] as bool,
      primaryColorValue: fields[4] as int,
      backgroundColorValue: fields[5] as int,
      surfaceColorValue: fields[6] as int,
      onPrimaryColorValue: fields[7] as int,
      onBackgroundColorValue: fields[8] as int,
      onSurfaceColorValue: fields[9] as int,
      fontFamily: fields[10] as String,
      fontSize: fields[11] as double,
      lineHeight: fields[12] as double,
      paperTexture: fields[13] as PaperTexture,
    );
  }

  @override
  void write(BinaryWriter writer, ReaderTheme obj) {
    writer
      ..writeByte(14)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.displayName)
      ..writeByte(3)
      ..write(obj.isDark)
      ..writeByte(4)
      ..write(obj.primaryColorValue)
      ..writeByte(5)
      ..write(obj.backgroundColorValue)
      ..writeByte(6)
      ..write(obj.surfaceColorValue)
      ..writeByte(7)
      ..write(obj.onPrimaryColorValue)
      ..writeByte(8)
      ..write(obj.onBackgroundColorValue)
      ..writeByte(9)
      ..write(obj.onSurfaceColorValue)
      ..writeByte(10)
      ..write(obj.fontFamily)
      ..writeByte(11)
      ..write(obj.fontSize)
      ..writeByte(12)
      ..write(obj.lineHeight)
      ..writeByte(13)
      ..write(obj.paperTexture);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ReaderThemeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
