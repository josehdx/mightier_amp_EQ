import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../bluetooth/NuxDeviceControl.dart';

class DebugConsole extends StatefulWidget {
  static String output = "";
  static final ValueNotifier<int> _revision = ValueNotifier<int>(0);

  const DebugConsole({Key? key}) : super(key: key);

  static void print(Object? value) {
    output += "$value\n";
    _revision.value++;
  }

  static void printHex(List<int> array) {
    output += '[ ';
    output += array
        .map((x) => '${x < 16 ? '0' : ''}${x.toRadixString(16)}')
        .join(" ");
    output += ']\n';
    _revision.value++;
  }

  static void printString(Object? value) {
    output += "$value\n";
    _revision.value++;
  }

  @override
  State<DebugConsole> createState() => _DebugConsoleState();
}

class _DebugConsoleState extends State<DebugConsole> {
  late final TextEditingController _controller;
  bool _sharing = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: DebugConsole.output);
    DebugConsole._revision.addListener(_onLogUpdated);
  }

  @override
  void dispose() {
    DebugConsole._revision.removeListener(_onLogUpdated);
    _controller.dispose();
    super.dispose();
  }

  void _onLogUpdated() {
    if (!mounted) return;
    _controller.text = DebugConsole.output;
  }

  String _twoDigits(int n) => n.toString().padLeft(2, '0');

  Future<void> _shareLogFile() async {
    if (_sharing) return;
    if (DebugConsole.output.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Debug console log is empty.")),
      );
      return;
    }

    setState(() {
      _sharing = true;
    });

    try {
      final box = context.findRenderObject() as RenderBox?;
      final Rect? shareOrigin =
          box != null ? (box.localToGlobal(Offset.zero) & box.size) : null;

      final DateTime now = DateTime.now();
      final String stamp =
          "${now.year}${_twoDigits(now.month)}${_twoDigits(now.day)}_"
          "${_twoDigits(now.hour)}${_twoDigits(now.minute)}${_twoDigits(now.second)}";

      final ctrl = NuxDeviceControl.instance();
      final String header =
          "=== Mightier Amp Debug Log ($now) ===\n"
          "Device Profile: ${ctrl.device.productName} (${ctrl.device.productStringId})\n"
          "Connected: ${ctrl.isConnected}\n"
          "=====================================\n\n";

      final Directory tempDir = await getTemporaryDirectory();
      final File logFile =
          File("${tempDir.path}/mightier_amp_debug_$stamp.log");
      await logFile.writeAsString(header + DebugConsole.output, flush: true);

      await Share.shareXFiles(
        [XFile(logFile.path, mimeType: 'text/plain')],
        subject: "Mightier Amp Debug Log ($stamp)",
        sharePositionOrigin: shareOrigin,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to share log file: $e")),
      );
    } finally {
      if (mounted) {
        setState(() {
          _sharing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Debug console"),
        actions: [
          IconButton(
            tooltip: "Share Log File",
            icon: const Icon(Icons.share),
            onPressed: _sharing ? null : _shareLogFile,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: TextField(
                  maxLines: null,
                  readOnly: true,
                  controller: _controller,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: _sharing ? null : _shareLogFile,
                    icon: const Icon(Icons.share, size: 18),
                    label: const Text("Share File"),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Clipboard.setData(
                          ClipboardData(text: DebugConsole.output));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text("Copied logs to clipboard."),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                    child: const Text("Copy"),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      DebugConsole.output = "";
                      _controller.clear();
                    },
                    child: const Text("Clear"),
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
