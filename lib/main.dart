import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'data/flashcard.dart';
import 'data/hive_boxes.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();                  // Khởi tạo Hive cho Flutter
  Hive.registerAdapter(FlashcardAdapter());  // Đăng ký TypeAdapter
  await Hive.openBox<Flashcard>('cards');    // Mở box lưu thẻ

  await _seedIfEmpty();                      // Nạp dữ liệu mẫu cho lần đầu

  runApp(const FlashyApp());
}

class FlashyApp extends StatelessWidget {
  const FlashyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flashy',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      home: const HomeScreen(),
    );
  }
}

Future<void> _seedIfEmpty() async {
  final box = Boxes.cards;
  if (box.isEmpty) {
    final now = DateTime.now();
    final samples = [
      Flashcard(id: 1, front: 'apple', back: 'quả táo', due: now),
      Flashcard(id: 2, front: 'book', back: 'quyển sách', due: now),
      Flashcard(id: 3, front: 'efficient', back: 'hiệu quả', due: now),
      Flashcard(id: 4, front: 'improve', back: 'cải thiện', due: now),
      Flashcard(id: 5, front: 'internship', back: 'thực tập', due: now),
    ];
    for (final c in samples) {
      await box.add(c);
    }
  }
}
