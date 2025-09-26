import 'package:hive_flutter/hive_flutter.dart';
import 'flashcard.dart';

class Boxes {
  static Box<Flashcard> get cards => Hive.box<Flashcard>('cards');
}
