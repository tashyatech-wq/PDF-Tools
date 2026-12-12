import 'package:flutter/material.dart';

/// Full-screen step shown after the system picker returns several files.
///
/// Android's multi-select picker does not tell us the order files were tapped
/// in, so the user confirms it here: tap the files in the order they should
/// appear. Numbers start pre-filled from the order the picker returned.
///
/// Resolves to the indices of [names] in the chosen order, or null if the
/// user backs out.
Future<List<int>?> showOrderFilesScreen(
  BuildContext context, {
  required List<String> names,
}) {
  return Navigator.of(context).push<List<int>>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => OrderFilesScreen(names: names),
    ),
  );
}

class OrderFilesScreen extends StatefulWidget {
  const OrderFilesScreen({super.key, required this.names});

  final List<String> names;

  @override
  State<OrderFilesScreen> createState() => _OrderFilesScreenState();
}

class _OrderFilesScreenState extends State<OrderFilesScreen> {
  /// File indices in numbering order: `_order[0]` is number 1.
  late final List<int> _order = List<int>.generate(
    widget.names.length,
    (i) => i,
  );

  void _toggle(int index) {
    setState(() {
      if (!_order.remove(index)) _order.add(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = widget.names.length;
    final remaining = total - _order.length;
    final complete = remaining == 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Set the order'),
        actions: [
          TextButton(
            onPressed: _order.isEmpty ? null : () => setState(_order.clear),
            child: const Text('Start over'),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: theme.colorScheme.primaryContainer,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Text(
              'Check the order. Files merge from 1 downwards. Tap files in '
              'the order you want them, 1, then 2, then 3. Tap a numbered '
              'file to remove its number. Wrong order? Tap Start over.',
              style: TextStyle(color: theme.colorScheme.onPrimaryContainer),
            ),
          ),
          Expanded(
            child: ListView.separated(
              itemCount: total,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final pos = _order.indexOf(i);
                final numbered = pos >= 0;
                return ListTile(
                  onTap: () => _toggle(i),
                  leading: numbered
                      ? CircleAvatar(
                          radius: 15,
                          backgroundColor: theme.colorScheme.primary,
                          foregroundColor: theme.colorScheme.onPrimary,
                          child: Text(
                            '${pos + 1}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        )
                      : Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: theme.colorScheme.outline,
                              width: 1.5,
                            ),
                          ),
                        ),
                  title: Text(
                    widget.names[i],
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: complete
                      ? () => Navigator.of(
                          context,
                        ).pop(List<int>.unmodifiable(_order))
                      : null,
                  child: Text(
                    complete
                        ? 'Done'
                        : 'Number $remaining more file'
                              '${remaining == 1 ? '' : 's'}',
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
