import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../services/app_open_ad_service.dart';
import '../services/pdf_service.dart';
import '../services/interstitial_ad_service.dart';
import '../services/save_file.dart';
import '../widgets/busy_dialog.dart';
import '../widgets/native_tool_ad.dart';
import '../widgets/order_files_screen.dart';
import '../widgets/result_cards.dart';
import '../widgets/saved_files_picker.dart';

class _PickedFile {
  _PickedFile(this.name, this.size, this.bytes) : id = _nextId++;
  static int _nextId = 0;

  /// Stable identity so the reorderable list keeps the right row when files
  /// share a name.
  final int id;
  final String name;
  final int size;
  final Uint8List bytes;
}

/// Orders names the way people expect ("scan2" before "scan10"), ignoring case.
int _naturalCompare(String a, String b) {
  final re = RegExp(r'(\d+)|(\D+)');
  final pa = re.allMatches(a.toLowerCase()).map((m) => m.group(0)!).toList();
  final pb = re.allMatches(b.toLowerCase()).map((m) => m.group(0)!).toList();
  for (var i = 0; i < pa.length && i < pb.length; i++) {
    final x = pa[i];
    final y = pb[i];
    final nx = int.tryParse(x);
    final ny = int.tryParse(y);
    final c = (nx != null && ny != null)
        ? nx.compareTo(ny)
        : x.trim().compareTo(y.trim());
    if (c != 0) return c;
  }
  return pa.length.compareTo(pb.length);
}

class MergeScreen extends StatefulWidget {
  const MergeScreen({super.key});

  @override
  State<MergeScreen> createState() => _MergeScreenState();
}

class _MergeScreenState extends State<MergeScreen> {
  final List<_PickedFile> _files = [];
  bool _working = false;
  String? _error;
  String? _successMessage;
  String? _notice;

  Future<void> _addFiles() async {
    // The file picker is a separate activity, so returning from it takes
    // the app through a pause/resume cycle indistinguishable, to
    // AppOpenAdService, from the user returning from somewhere else. Left
    // unsuppressed, the resume fires a full-screen app-open ad that bumps
    // the user off this screen right as they come back.
    AppOpenAdService.instance.suppressNextResume();
    final List<PlatformFile> picked;
    try {
      // file_picker 13.x: pickFiles() always multi-selects and returns the
      // list directly (empty, never null, if the user cancels).
      picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );
    } finally {
      AppOpenAdService.instance.clearSuppression();
    }
    if (picked.isEmpty) return;
    final loaded = <_PickedFile>[];
    for (final f in picked) {
      final bytes = await f.readAsBytes();
      loaded.add(_PickedFile(f.name, bytes.length, bytes));
    }
    // The system picker returns files in its own order, which is not
    // necessarily the order they were tapped in, so let the user confirm the
    // sequence. Numbers start pre-filled from the picker's order.
    if (!mounted) return;
    var ordered = loaded;
    if (loaded.length > 1) {
      final order = await showOrderFilesScreen(
        context,
        names: [for (final f in loaded) f.name],
      );
      if (order == null || !mounted) return;
      ordered = [for (final i in order) loaded[i]];
    }
    setState(() {
      _error = null;
      _successMessage = null;
      _files.addAll(ordered);
      _notice =
          'Added ${ordered.length} file${ordered.length == 1 ? '' : 's'}'
          ' (${_files.length} in total), in the order you set.';
    });
  }

  /// Adds exactly one PDF, at the end of the list. Android's multi-select
  /// picker does not report the order files were tapped in, so adding one at
  /// a time is the only way to get a guaranteed sequence.
  Future<void> _addOne() async {
    AppOpenAdService.instance.suppressNextResume();
    final PlatformFile? picked;
    try {
      picked = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );
    } finally {
      AppOpenAdService.instance.clearSuppression();
    }
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    if (!mounted) return;
    setState(() {
      _error = null;
      _successMessage = null;
      _files.add(_PickedFile(picked!.name, bytes.length, bytes));
      _notice = 'Added "${picked.name}" at position ${_files.length}.';
    });
  }

  Future<void> _addFromSaved() async {
    final picked = await pickFromSavedFiles(context, allowMultiple: true);
    if (picked == null || picked.isEmpty || !mounted) return;
    final loaded = <_PickedFile>[];
    for (final f in picked) {
      final bytes = await File(f.path).readAsBytes();
      loaded.add(_PickedFile(f.name, bytes.length, bytes));
    }
    setState(() {
      _error = null;
      _successMessage = null;
      _files.addAll(loaded);
      _notice =
          'Added ${loaded.length} file${loaded.length == 1 ? '' : 's'}'
          ' (${_files.length} in total).';
    });
  }

  void _reorder(int oldIndex, int newIndex) {
    setState(() {
      _files.insert(newIndex, _files.removeAt(oldIndex));
    });
  }

  void _sortByName() {
    setState(() => _files.sort((a, b) => _naturalCompare(a.name, b.name)));
  }

  void _move(int index, int delta) {
    final j = index + delta;
    if (j < 0 || j >= _files.length) return;
    setState(() {
      final tmp = _files[index];
      _files[index] = _files[j];
      _files[j] = tmp;
    });
  }

  Future<void> _merge() async {
    setState(() {
      _working = true;
      _error = null;
      _successMessage = null;
    });
    try {
      final bytes = await runBusy<Uint8List>(
        context,
        message: 'Merging files…',
        action: (_) => PdfService.merge(_files.map((f) => f.bytes).toList()),
      );
      if (!mounted) return;
      await runBusy<void>(
        context,
        message: 'Saving…',
        action: (_) => saveAndExport(bytes, 'merged.pdf'),
      );
      setState(
        () => _successMessage =
            'Merged into one PDF — ${formatBytes(bytes.length)}. Saved in Saved.',
      );
      InterstitialAdService.instance.showAfterExport();
    } catch (e) {
      setState(() => _error = 'Could not merge these files: $e');
    } finally {
      setState(() => _working = false);
    }
  }

  Widget _tileButton(IconData icon, VoidCallback? onPressed) => IconButton(
    icon: Icon(icon, size: 18),
    onPressed: onPressed,
    visualDensity: VisualDensity.compact,
    padding: EdgeInsets.zero,
    constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
  );

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PickFileTile(
            icon: Icons.content_copy_rounded,
            label: 'Add PDFs',
            sublabel: 'Select several PDFs, then set their order',
            onTap: _addFiles,
          ),
          const SizedBox(height: 8),
          PickFileTile(
            icon: Icons.format_list_numbered_rounded,
            label: 'Add one by one',
            sublabel: 'Keeps the exact order you pick them in',
            onTap: _addOne,
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _addFromSaved,
            icon: const Icon(Icons.folder_rounded, size: 18),
            label: const Text('Choose from Saved Files'),
          ),
          if (_files.isEmpty)
            const InfoCard(
              title: 'How merging works',
              body:
                  '\n1. Tap Add PDFs and select several files at once: in the '
                  'file picker, tap and hold one file, then tap the others. '
                  'You can add more later, or choose from Saved Files.\n'
                  '2. Check the numbers. Files merge top to bottom. Press and '
                  'hold a file, then drag it, or use the arrows. Sort A–Z '
                  'orders them by name.\n'
                  '3. Tap Merge files, then name and save your PDF.\n\n'
                  'Tip: after you pick several files, a Set the order screen '
                  'opens. Tap the files 1, 2, 3 in the order you want. You '
                  'can also use Add one by one, or Saved Files, which keeps '
                  'the order you tap.',
            ),
          if (_files.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _notice ?? '${_files.length} in merge order',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: Theme.of(context).hintColor,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: _files.length > 1 ? _sortByName : null,
                  icon: const Icon(Icons.sort_by_alpha, size: 18),
                  label: const Text('Sort A–Z'),
                ),
              ],
            ),
            Text(
              'Merged top to bottom. Press and hold a file to drag it, or use the arrows.',
              style: TextStyle(
                fontSize: 12.5,
                color: Theme.of(context).hintColor,
              ),
            ),
            const SizedBox(height: 8),
            ReorderableListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              onReorderItem: _reorder,
              children: [
                for (var i = 0; i < _files.length; i++)
                  Card(
                    key: ValueKey(_files[i].id),
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      dense: true,
                      leading: CircleAvatar(
                        radius: 13,
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      title: Text(
                        _files[i].name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(formatBytes(_files[i].size)),
                      contentPadding: const EdgeInsets.only(left: 12, right: 4),
                      minLeadingWidth: 28,
                      horizontalTitleGap: 10,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Quick drag: grab the handle. Long-pressing
                          // anywhere on the tile drags it too.
                          ReorderableDragStartListener(
                            index: i,
                            child: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 6),
                              child: Icon(Icons.drag_handle_rounded, size: 22),
                            ),
                          ),
                          _tileButton(
                            Icons.arrow_upward,
                            i == 0 ? null : () => _move(i, -1),
                          ),
                          _tileButton(
                            Icons.arrow_downward,
                            i == _files.length - 1 ? null : () => _move(i, 1),
                          ),
                          _tileButton(
                            Icons.close,
                            () => setState(() {
                              _files.removeAt(i);
                              _notice = null;
                            }),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 18),
          FilledButton(
            onPressed: (_files.length >= 2 && !_working) ? _merge : null,
            child: _working
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Merge files'),
          ),
          if (_files.length == 1)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Add one more file to merge.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  color: Theme.of(context).hintColor,
                ),
              ),
            ),
          if (_successMessage != null) SuccessCard(message: _successMessage!),
          if (_error != null) ErrorCard(message: _error!),
          const SizedBox(height: 18),
          const NativeToolAd(),
        ],
      ),
    );
  }
}
