import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/bloom_provider.dart';
import '../../models/ritual.dart';
import '../../models/ritual_bundle.dart';

class CreateBundleDialog extends StatefulWidget {
  final RitualBundle? bundleToEdit;
  const CreateBundleDialog({super.key, this.bundleToEdit});

  static void show(BuildContext context, {RitualBundle? bundleToEdit}) {
    showDialog(
      context: context,
      builder: (_) => CreateBundleDialog(bundleToEdit: bundleToEdit),
    );
  }

  @override
  State<CreateBundleDialog> createState() => _CreateBundleDialogState();
}

class _CreateBundleDialogState extends State<CreateBundleDialog> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _emoji = '🎁';
  List<Ritual> _selectedRituals = [];

  @override
  void initState() {
    super.initState();
    if (widget.bundleToEdit != null) {
      _titleCtrl.text = widget.bundleToEdit!.title;
      _descCtrl.text = widget.bundleToEdit!.description;
      _emoji = widget.bundleToEdit!.emoji;
      _selectedRituals = List.from(widget.bundleToEdit!.rituals);
    }
  }

  @override
  Widget build(BuildContext context) {
    final allRituals = context.read<BloomProvider>().rituals;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title:
          Text(widget.bundleToEdit == null ? 'Create Bundle' : 'Edit Bundle'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: _titleCtrl,
                decoration: const InputDecoration(labelText: 'Title')),
            TextField(
                controller: _descCtrl,
                decoration: const InputDecoration(labelText: 'Description')),
            const SizedBox(height: 12),
            const Text('Select Rituals to include:'),
            ...allRituals.map((r) {
              final isSelected = _selectedRituals.any((sr) => sr.id == r.id);
              return CheckboxListTile(
                title: Text('${r.emoji} ${r.name}'),
                value: isSelected,
                onChanged: (val) {
                  setState(() {
                    if (val == true) {
                      _selectedRituals.add(r);
                    } else {
                      _selectedRituals.removeWhere((sr) => sr.id == r.id);
                    }
                  });
                },
              );
            }),
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () {
            if (_titleCtrl.text.isEmpty || _selectedRituals.isEmpty) return;
            final newBundle = RitualBundle(
              id: widget.bundleToEdit?.id ??
                  DateTime.now().millisecondsSinceEpoch.toString(),
              title: _titleCtrl.text,
              description: _descCtrl.text,
              emoji: _emoji,
              rituals: _selectedRituals,
            );

            final provider = context.read<BloomProvider>();
            if (widget.bundleToEdit == null) {
              provider.createBundle(newBundle);
            } else {
              provider.updateBundle(newBundle);
            }
            Navigator.pop(context);
          },
          child: const Text('Save'),
        ),
      ],
    );
  }
}
