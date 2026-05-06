
part of 'admin_model.dart';

class AdminUserAdapter extends TypeAdapter<AdminUser> {
  @override
  final int typeId = 1;

  @override
  AdminUser read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AdminUser(
      id:          fields[0] as String,
      username:    fields[1] as String,
      password:    fields[2] as String,
      fullName:    fields[3] as String,
      email:       fields[4] as String,
      department:  fields[5] as String,
      phone:       fields[6] as String,
      status:      fields[7] as String,
      isDefault:   fields[8] as bool,
      requestedAt: fields[9] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, AdminUser obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.username)
      ..writeByte(2)
      ..write(obj.password)
      ..writeByte(3)
      ..write(obj.fullName)
      ..writeByte(4)
      ..write(obj.email)
      ..writeByte(5)
      ..write(obj.department)
      ..writeByte(6)
      ..write(obj.phone)
      ..writeByte(7)
      ..write(obj.status)
      ..writeByte(8)
      ..write(obj.isDefault)
      ..writeByte(9)
      ..write(obj.requestedAt);
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdminUserAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;

  @override
  int get hashCode => typeId.hashCode;
}
