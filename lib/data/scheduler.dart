import 'flashcard.dart';

/// quality: 0..5  (Again=2, Good=4, Easy=5)
void schedule(Flashcard c, int quality) {
  final q = quality.clamp(0, 5);

  // Cập nhật Ease Factor (SM-2)
  c.easeFactor = (c.easeFactor + (0.1 - (5 - q) * (0.08 + (5 - q) * 0.02)))
      .clamp(1.3, 3.0);

  if (q < 3) {
    // Trả lời kém: reset chuỗi lặp
    c.repetition = 0;
    c.interval = 1;
  } else {
    c.repetition += 1;
    if (c.repetition == 1) {
      c.interval = 1;
    } else if (c.repetition == 2) {
      c.interval = 6;
    } else {
      c.interval = (c.interval * c.easeFactor).round().clamp(1, 3650);
    }
  }
  c.due = DateTime.now().add(Duration(days: c.interval));
}
