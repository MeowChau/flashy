import 'package:hive/hive.dart';

class Flashcard {
  int id;
  String front;
  String back;
  double easeFactor; // EF của SM-2 (mặc định 2.5)
  int interval;      // số ngày
  int repetition;    // số lần ôn liên tiếp (đạt >=3)
  DateTime due;      // ngày ôn tiếp theo

  Flashcard({
    required this.id,
    required this.front,
    required this.back,
    this.easeFactor = 2.5,
    this.interval = 0,
    this.repetition = 0,
    DateTime? due,
  }) : due = due ?? DateTime.now();
}

// --------- Hive TypeAdapter (không cần codegen) ----------
class FlashcardAdapter extends TypeAdapter<Flashcard> {
  @override
  final int typeId = 0;

  @override
  Flashcard read(BinaryReader reader) {
    return Flashcard(
      id: reader.read() as int,
      front: reader.read() as String,
      back: reader.read() as String,
      easeFactor: reader.read() as double,
      interval: reader.read() as int,
      repetition: reader.read() as int,
      due: reader.read() as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Flashcard obj) {
    writer
      ..write(obj.id)
      ..write(obj.front)
      ..write(obj.back)
      ..write(obj.easeFactor)
      ..write(obj.interval)
      ..write(obj.repetition)
      ..write(obj.due);
  }
}
