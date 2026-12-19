import 'package:flutter/material.dart';

import '../../bluetooth/PresetPreloader.dart';
import '../../midi/MidiControllerManager.dart';
import '../../midi/controllers/MidiController.dart';

class MidiStatusBanner extends StatelessWidget {
  const MidiStatusBanner({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<MidiControllerBannerStatus?>(
      valueListenable: MidiControllerManager().bannerNotifier,
      builder: (context, status, _) {
        if (status == null) {
          return const SizedBox.shrink();
        }
        return ValueListenableBuilder<PresetSyncStatus>(
          valueListenable: PresetPreloader.instance.statusNotifier,
          builder: (context, syncStatus, __) {
            final Color accent =
                status.connected ? Colors.greenAccent : Colors.redAccent;
            final IconData icon = status.type == ControllerType.MidiUsb
                ? (status.connected ? Icons.usb : Icons.usb_off)
                : (status.connected
                    ? Icons.bluetooth_connected
                    : Icons.bluetooth_disabled);
            final String stateLabel =
                status.connected ? "connected" : "disconnected";
            final double topPadding = syncStatus.isSyncing ? 74.0 : 8.0;

            return IgnorePointer(
              child: SafeArea(
                bottom: false,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: AnimatedPadding(
                    duration: const Duration(milliseconds: 200),
                    padding: EdgeInsets.fromLTRB(12.0, topPadding, 12.0, 8.0),
                    child: Material(
                      elevation: 6,
                      borderRadius: BorderRadius.circular(10),
                      color: const Color.fromARGB(242, 33, 33, 33),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: accent, width: 1.5),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        child: Row(
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            Icon(icon, color: accent, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                "${status.transportLabel} $stateLabel: ${status.name}",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
