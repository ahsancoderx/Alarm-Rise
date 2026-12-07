import 'package:flutter/material.dart';

import 'hunt_item.dart';

class HuntItemSelectScreen extends StatefulWidget {
  /// Pehle se selected ids. Khali = sab.
  final Set<String> initial;
  const HuntItemSelectScreen({super.key, required this.initial});

  @override
  State<HuntItemSelectScreen> createState() => _HuntItemSelectScreenState();
}

class _HuntItemSelectScreenState extends State<HuntItemSelectScreen> {
  static const _accent = Color(0xFFF59E0B);

  late final Set<String> _sel;
  final _keys = {for (final c in huntCategories) c: GlobalKey()};

  @override
  void initState() {
    super.initState();
    _sel = widget.initial.isEmpty
        ? huntItems.map((i) => i.id).toSet()
        : {...widget.initial};
  }

  bool get _allSelected => _sel.length == huntItems.length;

  void _toggleAll(bool? v) => setState(() {
        if (v == true) {
          _sel.addAll(huntItems.map((i) => i.id));
        } else {
          _sel.clear();
        }
      });

  void _toggle(String id) => setState(() {
        _sel.contains(id) ? _sel.remove(id) : _sel.add(id);
      });

  void _jumpTo(String category) {
    final ctx = _keys[category]?.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _ok() {
    if (_sel.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kam az kam 1 item chunein')),
      );
      return;
    }
    Navigator.of(context).pop(_sel);
  }

  @override
  Widget build(BuildContext context) {
    final cats = huntCategories
        .where((c) => huntItems.any((i) => i.category == c))
        .toList();

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 90,
        leading: TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        title: const Text('Select items'),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: _ok,
            child: const Text('OK',
                style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
      body: Column(
        children: [
          // Category chips: tap karo to wahan scroll ho jaye
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: cats.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ActionChip(
                label: Text(cats[i]),
                onPressed: () => _jumpTo(cats[i]),
              ),
            ),
          ),
          CheckboxListTile(
            value: _allSelected,
            onChanged: _toggleAll,
            controlAffinity: ListTileControlAffinity.leading,
            dense: true,
            title: Text('All (${huntItems.length})  •  ${_sel.length} selected'),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final c in cats) _section(c),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _section(String category) {
    final items = huntItems.where((i) => i.category == category).toList();
    return Column(
      key: _keys[category],
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 10),
          child: Text(category,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        ),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1,
          children: [for (final item in items) _tile(item)],
        ),
      ],
    );
  }

  Widget _tile(HuntItem item) {
    final on = _sel.contains(item.id);
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _toggle(item.id),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: on ? _accent.withValues(alpha: 0.12) : null,
          border: Border.all(
            color: on ? _accent : Colors.grey.withValues(alpha: 0.4),
            width: on ? 2 : 1,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: 6,
              left: 6,
              child: Icon(
                on ? Icons.check_box_rounded : Icons.check_box_outline_blank,
                size: 20,
                color: on ? _accent : Colors.grey,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 24, 8, 8),
              child: Column(
                children: [
                  Expanded(
                    child: Image.asset(
                      item.asset,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => Center(
                        child: Text(item.emoji,
                            style: const TextStyle(fontSize: 34)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.name,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}