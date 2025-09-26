import 'package:flutter/material.dart';
import 'package:flip_card/flip_card.dart';

import '../data/hive_boxes.dart';
import '../data/flashcard.dart';
import '../data/scheduler.dart';

class StudyScreen extends StatefulWidget {
  final List<int> dueIndices; // các index thẻ đến hạn trong Box
  const StudyScreen(this.dueIndices, {super.key});

  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> {
  late List<int> _queue; // hàng đợi cho phiên hiện tại
  int _reviewed = 0;     // số thẻ đã hoàn tất trong phiên (Đúng)

  @override
  void initState() {
    super.initState();
    _queue = List<int>.from(widget.dueIndices);
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.dueIndices.length;
    final done = _queue.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(done ? 'Hoàn tất' : 'Học (${_reviewed}/$total)'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: done
            ? const Center(child: Text('Xong hết thẻ đến hạn!'))
            : Column(
          children: [
            Expanded(
              child: Builder(builder: (_) {
                final cardIndex = _queue.first;
                final card = Boxes.cards.getAt(cardIndex)!;
                return FlipCard(
                  direction: FlipDirection.HORIZONTAL,
                  front: _cardFace(card.front, 'Chạm để lật'),
                  back: _cardFace(card.back, 'Chạm để lật lại'),
                );
              }),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // SAI: quay lại cuối hàng đợi + đặt lịch lại theo SM-2 với chất lượng thấp
                OutlinedButton.icon(
                  icon: const Icon(Icons.close),
                  onPressed: () => _answer(correct: false),
                  label: const Text('Sai'),
                ),
                // ĐÚNG: ra khỏi phiên + cập nhật lịch theo SM-2 (Good)
                FilledButton.icon(
                  icon: const Icon(Icons.check),
                  onPressed: () => _answer(correct: true),
                  label: const Text('Đúng'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _cardFace(String text, String hint) {
    return Card(
      elevation: 2,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              Text(hint,
                  style: const TextStyle(fontSize: 12, color: Colors.black54)),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _answer({required bool correct}) async {
    final box = Boxes.cards;
    final cardIndex = _queue.removeAt(0);
    final Flashcard card = box.getAt(cardIndex)!;

    // Map về SM-2 rút gọn:
    //  - Sai  -> quality = 2 (q<3): reset chuỗi, I=1d
    //  - Đúng -> quality = 4 (>=3): I1=1d, I2=6d, sau nhân EF
    final quality = correct ? 4 : 2;
    schedule(card, quality);
    await box.putAt(cardIndex, card);

    if (!correct) {
      // Sai -> đưa lại cuối hàng đợi để ôn lại trong chính phiên này
      _queue.add(cardIndex);
    } else {
      // Đúng -> tăng bộ đếm đã hoàn tất
      _reviewed += 1;
    }

    setState(() {});
  }
}
