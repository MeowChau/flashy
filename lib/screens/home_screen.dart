import 'package:flutter/material.dart';
import '../data/hive_boxes.dart';
import '../data/flashcard.dart';
import 'add_card_screen.dart';
import 'study_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final box = Boxes.cards;
    final now = DateTime.now();

    final dueIndices = <int>[];
    for (var i = 0; i < box.length; i++) {
      final c = box.getAt(i)!;
      if (!c.due.isAfter(now)) dueIndices.add(i);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Flashy')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddCardScreen()),
          );
          setState(() {});
        },
        label: const Text('Thêm thẻ'),
        icon: const Icon(Icons.add),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: ListTile(
                title: const Text('Thẻ đến hạn hôm nay'),
                subtitle: Text('${dueIndices.length} / ${box.length} thẻ'),
                trailing: FilledButton(
                  onPressed: dueIndices.isEmpty
                      ? null
                      : () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => StudyScreen(dueIndices)),
                  ),
                  child: const Text('Học ngay'),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.separated(
                itemCount: box.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final c = box.getAt(i)!;
                  return ListTile(
                    title: Text(c.front),
                    subtitle: Text(
                      'Đến hạn: ${_fmt(c.due)} • EF ${c.easeFactor.toStringAsFixed(2)} • I ${c.interval}d',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        await box.deleteAt(i);
                        setState(() {});
                      },
                    ),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => AddCardScreen(editIndex: i)),
                      );
                      setState(() {});
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
}
