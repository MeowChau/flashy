import 'package:flutter/material.dart';
import '../data/hive_boxes.dart';
import '../data/flashcard.dart';

class AddCardScreen extends StatefulWidget {
  final int? editIndex;
  const AddCardScreen({super.key, this.editIndex});

  @override
  State<AddCardScreen> createState() => _AddCardScreenState();
}

class _AddCardScreenState extends State<AddCardScreen> {
  final frontCtrl = TextEditingController();
  final backCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.editIndex != null) {
      final c = Boxes.cards.getAt(widget.editIndex!)!;
      frontCtrl.text = c.front;
      backCtrl.text = c.back;
    }
  }

  @override
  void dispose() {
    frontCtrl.dispose();
    backCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.editIndex != null;

    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Sửa thẻ' : 'Thêm thẻ')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: frontCtrl,
              decoration: const InputDecoration(labelText: 'Mặt trước (EN)'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: backCtrl,
              decoration: const InputDecoration(labelText: 'Mặt sau (VI)'),
            ),
            const Spacer(),
            FilledButton(
              onPressed: () async {
                if (frontCtrl.text.trim().isEmpty ||
                    backCtrl.text.trim().isEmpty) {
                  return;
                }
                final box = Boxes.cards;
                if (editing) {
                  final c = box.getAt(widget.editIndex!)!;
                  c.front = frontCtrl.text.trim();
                  c.back = backCtrl.text.trim();
                  await box.putAt(widget.editIndex!, c);
                } else {
                  final id = DateTime.now().millisecondsSinceEpoch;
                  await box.add(Flashcard(
                    id: id,
                    front: frontCtrl.text.trim(),
                    back: backCtrl.text.trim(),
                  ));
                }
                if (!mounted) return;
                Navigator.pop(context);
              },
              child: Text(editing ? 'Lưu' : 'Thêm'),
            ),
          ],
        ),
      ),
    );
  }
}
