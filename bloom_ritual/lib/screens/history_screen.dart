import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/ritual.dart';
import '../services/storage_service.dart';
import '../theme.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  Map<String, List<Ritual>> _history = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final history = await StorageService.getHistory();
    final sortedKeys = history.keys.toList()..sort((a, b) => b.compareTo(a));
    final sorted = {for (var k in sortedKeys) k: history[k]!};
    if (mounted) {
      setState(() {
        _history = sorted;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloom = context.bloomTheme;
    final text = context.bloomText;

    return Scaffold(
      backgroundColor: bloom.bg,
      appBar: AppBar(
        title: const Text('📜 Riwayat Ritual'),
        backgroundColor: bloom.bg,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: bloom.primary))
          : _history.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🌱', style: TextStyle(fontSize: 64)),
                  const SizedBox(height: 16),
                  Text('Belum ada riwayat', style: text.bodyBold),
                  const SizedBox(height: 8),
                  Text(
                    'Selesaikan ritual pertamamu hari ini!',
                    style: text.caption,
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(24),
              itemCount: _history.length,
              itemBuilder: (context, index) {
                final dateKey = _history.keys.elementAt(index);
                final rituals = _history[dateKey]!;
                final done = rituals.where((r) => r.isDone).length;
                final date = DateTime.parse(dateKey);
                final formatted = DateFormat(
                  'EEEE, d MMMM yyyy',
                  'id_ID',
                ).format(date);
                final isAllDone = done == rituals.length && rituals.isNotEmpty;

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: bloom.bgCard,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              formatted,
                              style: text.bodyBold.copyWith(fontSize: 15),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isAllDone
                                  ? bloom.success.withOpacity(0.15)
                                  : bloom.primaryLight,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '$done/${rituals.length}',
                              style: text.caption.copyWith(
                                color: isAllDone
                                    ? bloom.success
                                    : bloom.primaryDark,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...rituals.map(
                        (r) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                r.isDone ? '✅' : '⭕',
                                style: const TextStyle(fontSize: 14),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                r.emoji,
                                style: const TextStyle(fontSize: 14),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      r.name,
                                      style: text.body.copyWith(
                                        fontSize: 13,
                                        decoration: r.isDone
                                            ? TextDecoration.lineThrough
                                            : null,
                                      ),
                                    ),
                                    if (r.note != null && r.note!.isNotEmpty)
                                      Text(
                                        '"${r.note}"',
                                        style: text.caption.copyWith(
                                          fontStyle: FontStyle.italic,
                                          color: bloom.primaryDark,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
