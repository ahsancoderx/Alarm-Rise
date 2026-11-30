import 'package:flutter/material.dart';

import 'hunt_item.dart';

/// selectedId '' ka matlab Random.
class HuntItemPicker extends StatelessWidget {
  final String selectedId;
  final ValueChanged<String> onChanged;

  const HuntItemPicker({
    super.key,
    required this.selectedId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Kya scan karna hai?',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        const Text(
          'Random chunein to har baar alag cheez aayegi',
          style: TextStyle(fontSize: 12),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('🎲 Random'),
              selected: selectedId.isEmpty,
              onSelected: (_) => onChanged(''),
            ),
            for (final item in huntItems)
              ChoiceChip(
                label: Text('${item.emoji} ${item.name}'),
                selected: selectedId == item.id,
                onSelected: (_) => onChanged(item.id),
              ),
          ],
        ),
      ],
    );
  }
}