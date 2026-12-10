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
import '../widgets/result_cards.dart';
import '../widgets/saved_files_picker.dart';

class CompressScreen extends StatefulWidget {
  const CompressScreen({super.key});

  @override
  State<CompressScreen> createState() => _CompressScreenState();
}

class _CompressScreenState extends State<CompressScreen> {
  String? _name;
  Uint8List? _bytes;
  PdfCompressionMode _mode = PdfCompressionMode.recommended;
  bool _working = false;
  String? _error;
  String? _successMessage;

  Future<void> _pick() async {
    // See the matching comment in merge_screen.dart: suppress the
    // app-open ad across the file picker round-trip so it doesn't fire
    // over this screen the instant the picker closes.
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
    final file = picked;
    final bytes = await file.readAsBytes();
    _applyPicked(file.name, bytes);
  }

  Future<void> _pickFromSaved() async {
    final picked = await pickFromSavedFiles(context, allowMultiple: false);
    if (picked == null || picked.isEmpty || !mounted) return;
    final file = picked.first;
    final bytes = await File(file.path).readAsBytes();
    _applyPicked(file.name, bytes);
  }

  void _applyPicked(String name, Uint8List bytes) {
    setState(() {
      _name = name;
      _bytes = bytes;
      _error = null;
      _successMessage = null;
    });
  }

  Future<void> _run() async {
    if (_bytes == null) return;
    setState(() {
      _working = true;
      _error = null;
      _successMessage = null;
    });
    try {
      final result = await runBusy<PdfCompressionResult>(
        context,
        message: 'Preparing compression…',
        action: (busy) => PdfService.compress(
          _bytes!,
          mode: _mode,
          onProgress: (done, total, step) =>
              busy.value = total > 0 ? '$step $done of $total' : step,
        ),
      );
      final baseName = (_name ?? 'file.pdf').replaceAll(
        RegExp(r'\.pdf$', caseSensitive: false),
        '',
      );
      final outName = '$baseName-compressed.pdf';
      if (result.isSmaller) {
        if (!mounted) return;
        await runBusy<void>(
          context,
          message: 'Saving…',
          action: (_) => saveAndExport(result.bytes, outName),
        );
        final msg =
            '${formatBytes(result.originalSize)} → ${formatBytes(result.compressedSize)} — ${result.savedPercent.toStringAsFixed(1)}% smaller (${result.method}). Saved in Saved.';
        setState(() => _successMessage = msg);
        InterstitialAdService.instance.showAfterExport();
      } else {
        final modeLabel = switch (_mode) {
          PdfCompressionMode.highQuality =>
            'High Quality cleaned streams and metadata',
          PdfCompressionMode.recommended =>
            'Recommended tried clean rebuild and image compression',
          PdfCompressionMode.extreme =>
            'Extreme created a lower-quality scanned copy too',
        };
        setState(
          () => _successMessage =
              '$modeLabel, but every output was larger than the original. This PDF is already optimized.',
        );
      }
    } catch (e) {
      setState(() => _error = 'Could not compress this file: $e');
    } finally {
      setState(() => _working = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PickFileTile(
            icon: Icons.compress_rounded,
            label: _name ?? 'Choose a PDF',
            sublabel: _bytes == null
                ? 'One file at a time'
                : formatBytes(_bytes!.length),
            onTap: _pick,
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _pickFromSaved,
            icon: const Icon(Icons.folder_rounded, size: 18),
            label: const Text('Choose from Saved Files'),
          ),
          if (_bytes == null)
            const InfoCard(
              title: 'How compressing works',
              body:
                  '\n1. Choose a PDF.\n'
                  '2. Pick a level. High cleans the file without losing '
                  'quality. Best is the everyday choice: it rebuilds the file '
                  'and compresses images. Extreme gives the smallest file but '
                  'makes a scanned-style copy, so text looks softer and can '
                  'no longer be selected.\n'
                  '3. Tap Compress, then name and save your PDF.\n\n'
                  'Tip: start with Best, and use Extreme only if the file is '
                  'still too big.',
            ),
          if (_bytes != null) ...[
            const SizedBox(height: 18),
            SegmentedButton<PdfCompressionMode>(
              segments: const [
                ButtonSegment(
                  value: PdfCompressionMode.highQuality,
                  label: Text('High'),
                  icon: Icon(Icons.tune_rounded),
                ),
                ButtonSegment(
                  value: PdfCompressionMode.recommended,
                  label: Text('Best'),
                  icon: Icon(Icons.verified_rounded),
                ),
                ButtonSegment(
                  value: PdfCompressionMode.extreme,
                  label: Text('Extreme'),
                  icon: Icon(Icons.auto_fix_high_rounded),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: _working
                  ? null
                  : (selection) => setState(() {
                      _mode = selection.first;
                      _successMessage = null;
                      _error = null;
                    }),
            ),
            const SizedBox(height: 10),
            Text(
              _modeDescription,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5,
                color: Theme.of(context).hintColor,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: _working ? null : _run,
              child: _working
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Compress'),
            ),
          ],
          if (_successMessage != null) SuccessCard(message: _successMessage!),
          if (_error != null) ErrorCard(message: _error!),
          const SizedBox(height: 18),
          const NativeToolAd(),
        ],
      ),
    );
  }

  String get _modeDescription => switch (_mode) {
    PdfCompressionMode.highQuality =>
      'Safely cleans the PDF without reducing visual quality.',
    PdfCompressionMode.recommended =>
      'Best everyday choice. Tries clean rebuild plus image compression.',
    PdfCompressionMode.extreme =>
      'Smallest file. Creates a scanned copy, so text may look softer.',
  };
}
