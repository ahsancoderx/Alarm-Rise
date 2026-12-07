import 'package:flutter/material.dart';

import 'hunt_item.dart';
import 'hunt_item_select_screen.dart';

/// selectedId = comma wali ids, '' ka matlab sab items.
class HuntItemPicker extends StatelessWidget {
  final String selectedId;
  final ValueChanged<String> onChanged;

  const HuntItemPicker({
    super.key,
    required this.selectedId,
    required this.onChanged,
  });

  Future<void> _open(BuildContext context) async {
    final result = await Navigator.of(context).push<Set<String>>(
      MaterialPageRoute(
        builder: (_) =>
            HuntItemSelectScreen(initial: parseHuntIds(selectedId)),
      ),
    );
    if (result != null) onChanged(joinHuntIds(result));
  }

  @override
  Widget build(BuildContext context) {
    final count = huntPool(selectedId).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Kya scan karna hai?',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        const Text(
          'Alarm bajne par in mein se koi ek random item aayega',
          style: TextStyle(fontSize: 12),
        ),
        const SizedBox(height: 10),
        Card(
          child: ListTile(
            title: const Text('Select items',
                style: TextStyle(fontWeight: FontWeight.w600)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$count items',
                    style: const TextStyle(
                        color: Color(0xFFF59E0B),
                        fontWeight: FontWeight.w700)),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
            onTap: () => _open(context),
          ),
        ),
      ],
    );
  }
}