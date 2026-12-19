# mightier_amp_EQ — Project Snapshot (stack=Flutter / Dart, mode=sliced)

## Project Overview & Stack Summary

- **Repository:** `mightier_amp_EQ`
- **Detected Stack:** `Flutter / Dart` (`flutter`)
- **Tracked/Text Files Scanned:** `589` files (4456.2 KB excluding build/cache/binary/secrets)
- **Top File Types:** `.dart` (281), `(no ext)` (58), `.xml` (29), `.md` (26), `.h` (21), `.gradle` (19), `.yaml` (15), `.java` (15)

## Git Status, Recent Commits & Redacted Env
```

-- git log -n 8 --oneline --
3451885 sync
6f14ea1 sync
e7d4770 sync
29ed68e sync
f79f3ee sync
9a63374 sync
cabc80f gradle update
daaa6fa update
```

## Project File Tree (Filtered)
```
  .firebaserc                                                       317 bytes
  .flutter-plugins-dependencies                                   17521 bytes
  .gitignore                                                        774 bytes
  .metadata                                                         966 bytes
  LICENSE                                                          1107 bytes
  LICENSE.md                                                       1083 bytes
  PRIVACY_POLICY.md                                                1301 bytes
  README.md                                                        2725 bytes
  THIRD_PARTY_NOTICES.md                                         563278 bytes
  analysis_options.yaml                                            1564 bytes
  firebase.json                                                     304 bytes
  generate_html.sh                                                  669 bytes
  install.sh                                                      12894 bytes
  mightieramp.code-workspace                                         60 bytes
  pubspec.yaml                                                     5054 bytes
  android/.gitignore                                                262 bytes
  android/build.gradle                                              470 bytes
  android/gradle.properties                                         367 bytes
  android/gradlew                                                  4971 bytes
  android/gradlew.bat                                              2404 bytes
  android/local.properties                                          167 bytes
  android/settings.gradle                                           848 bytes
  android/settings_aar.gradle                                        15 bytes
  android/app/build.gradle                                         2593 bytes
  android/app/proguard-rules.pro                                     92 bytes
  android/app/src/debug/AndroidManifest.xml                         411 bytes
  android/app/src/debug/res/values/strings.xml                      116 bytes
  android/app/src/main/AndroidManifest.xml                         3675 bytes
  android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java     5353 bytes
  android/app/src/main/kotlin/com/tuntori/mightieramp/MainActivity.kt     6178 bytes
  android/app/src/main/res/drawable/launch_background.xml           434 bytes
  android/app/src/main/res/mipmap-anydpi-v26/launcher_icon.xml      264 bytes
  android/app/src/main/res/values/colors.xml                        120 bytes
  android/app/src/main/res/values/strings.xml                       110 bytes
  android/app/src/main/res/values/styles.xml                       1022 bytes
  android/app/src/profile/AndroidManifest.xml                       331 bytes
  android/gradle/wrapper/gradle-wrapper.jar                       53636 bytes
  android/gradle/wrapper/gradle-wrapper.properties                  231 bytes
  fastlane/metadata/android/en-US/full_description.txt              619 bytes
  fastlane/metadata/android/en-US/short_description.txt              59 bytes
  fastlane/metadata/android/en-US/title.txt                          12 bytes
  ios/.gitignore                                                    542 bytes
  ios/Podfile                                                      1605 bytes
  ios/Flutter/AppFrameworkInfo.plist                                741 bytes
  ios/Flutter/Debug.xcconfig                                        107 bytes
  ios/Flutter/Generated.xcconfig                                    673 bytes
  ios/Flutter/Release.xcconfig                                      109 bytes
  ios/Flutter/flutter_export_environment.sh                         712 bytes
  ios/Flutter/ephemeral/.swift_pm.lock                                0 bytes
  ios/Flutter/ephemeral/flutter_lldb_helper.py                     1276 bytes
  ios/Flutter/ephemeral/flutter_lldbinit                            108 bytes
  ios/Flutter/ephemeral/flutter_native_integration.env              523 bytes
  ios/Flutter/ephemeral/Packages/.packages/FlutterFramework/Package.swift      464 bytes
  ios/Flutter/ephemeral/Packages/.packages/FlutterFramework/Sources/FlutterFramework/FlutterFramework.swift       38 bytes
  ios/Flutter/ephemeral/Packages/FlutterGeneratedPluginSwiftPackage/Package.swift     2322 bytes
  ios/Flutter/ephemeral/Packages/FlutterGeneratedPluginSwiftPackage/Sources/FlutterGeneratedPluginSwiftPackage/FlutterGeneratedPluginSwiftPackage.swift       38 bytes
  ios/Runner/AppDelegate.swift                                      539 bytes
  ios/Runner/GeneratedPluginRegistrant.h                            378 bytes
  ios/Runner/GeneratedPluginRegistrant.m                           4740 bytes
  ios/Runner/Info.plist                                            4392 bytes
  ios/Runner/Runner-Bridging-Header.h                                38 bytes
  ios/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json      2440 bytes
  ios/Runner/Assets.xcassets/LaunchImage.imageset/Contents.json      391 bytes
  ios/Runner/Assets.xcassets/LaunchImage.imageset/README.md         336 bytes
  ios/Runner/Base.lproj/LaunchScreen.storyboard                    2377 bytes
  ios/Runner/Base.lproj/Main.storyboard                            1605 bytes
  ios/Runner.xcodeproj/project.pbxproj                            25716 bytes
  ios/Runner.xcodeproj/project.xcworkspace/contents.xcworkspacedata      135 bytes
  ios/Runner.xcodeproj/project.xcworkspace/xcshareddata/IDEWorkspaceChecks.plist      238 bytes
  ios/Runner.xcodeproj/project.xcworkspace/xcshareddata/WorkspaceSettings.xcsettings      226 bytes
  ios/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme      4105 bytes
  ios/Runner.xcworkspace/contents.xcworkspacedata                   224 bytes
  ios/Runner.xcworkspace/xcshareddata/IDEWorkspaceChecks.plist      238 bytes
  ios/Runner.xcworkspace/xcshareddata/WorkspaceSettings.xcsettings      226 bytes
  lib/directory_list.html                                         21245 bytes
  lib/generate_html.sh                                              669 bytes
  lib/main.dart                                                    2457 bytes
  lib/UI/mainTabs.dart                                            11414 bytes
  lib/UI/mightierIcons.dart                                        2209 bytes
  lib/UI/theme.dart                                                6275 bytes
  lib/UI/utils.dart                                                 607 bytes
  lib/UI/pages/DebugConsolePage.dart                               5434 bytes
  lib/UI/pages/calibration.dart                                    3649 bytes
  lib/UI/pages/developerPage.dart                                  8721 bytes
  lib/UI/pages/drumsPage.dart                                       309 bytes
  lib/UI/pages/hotkeysMainPage.dart                                3770 bytes
  lib/UI/pages/hotkeysSetup.dart                                   9676 bytes
  lib/UI/pages/jamTracks.dart                                      6763 bytes
  lib/UI/pages/midiControllers.dart                                3656 bytes
  lib/UI/pages/mighty_patches_importer.dart                        7891 bytes
  lib/UI/pages/presetEditor.dart                                   8840 bytes
  lib/UI/pages/settings.dart                                      14461 bytes
  lib/UI/pages/settings_advanced.dart                              2307 bytes
  lib/UI/pages/tunerPage.dart                                      9093 bytes
  lib/UI/pages/device_specific_settings/LiteMk2Settings.dart       2583 bytes
  lib/UI/pages/device_specific_settings/PlugAirSettings.dart       3721 bytes
  lib/UI/pages/device_specific_settings/PlugAirUsbSettings.dart     4832 bytes
  lib/UI/pages/device_specific_settings/PlugProMicSettings.dart     4230 bytes
  lib/UI/pages/device_specific_settings/PlugProSettings.dart       3506 bytes
  lib/UI/pages/device_specific_settings/PlugProUsbSettings.dart     6709 bytes
  lib/UI/pages/device_specific_settings/eq/MightySpaceSpeakerEQ.dart     5076 bytes
  lib/UI/pages/device_specific_settings/eq/PlugProEQSettings.dart     5682 bytes
  lib/UI/pages/device_specific_settings/eq/bt_audio_options.dart     1402 bytes
  lib/UI/pages/device_specific_settings/eq/eq_group.dart            970 bytes
  lib/UI/pages/drum_editor/DrumStyleBottomSheet.dart               4369 bytes
  lib/UI/pages/drum_editor/drumEditor.dart                        15432 bytes
  lib/UI/pages/drum_editor/drum_eq_bottom_sheet.dart               2114 bytes
  lib/UI/pages/drum_editor/drumstyle_scroll_picker.dart            2404 bytes
  lib/UI/pages/drum_editor/looperPage.dart                         6203 bytes
  lib/UI/pages/drum_editor/tap_buttons.dart                        3487 bytes
  lib/UI/pages/drum_editor/tempoTrainerSheet.dart                  7061 bytes
  lib/UI/popups/alertDialogs.dart                                  7032 bytes
  lib/UI/popups/changeCategory.dart                                4826 bytes
  lib/UI/popups/exportQRCode.dart                                  4722 bytes
  lib/UI/popups/hotkeyInput.dart                                   6660 bytes
  lib/UI/popups/midiControlInfo.dart                               1599 bytes
  lib/UI/popups/savePreset.dart                                    7761 bytes
  lib/UI/popups/selectPreset.dart                                  1386 bytes
  lib/UI/popups/selectTrack.dart                                   1853 bytes
  lib/UI/toneshare/cloud_authentication.dart                        902 bytes
  lib/UI/toneshare/cloud_login.dart                                4057 bytes
  lib/UI/toneshare/cloud_signup.dart                               4439 bytes
  lib/UI/toneshare/share_preset.dart                               3418 bytes
  lib/UI/toneshare/toneshare_home.dart                             1919 bytes
  lib/UI/toneshare/toneshare_main.dart                             1536 bytes
  lib/UI/widgets/MidiDeviceTile.dart                               1245 bytes
  lib/UI/widgets/ModeControl.dart                                  4168 bytes
  lib/UI/widgets/NuxAppBar.dart                                    8758 bytes
  lib/UI/widgets/VolumeDrawer.dart                                 3489 bytes
  lib/UI/widgets/app_drawer.dart                                   5887 bytes
  lib/UI/widgets/bottomBar.dart                                    1284 bytes
  lib/UI/widgets/circular_button.dart                               839 bytes
  lib/UI/widgets/deviceList.dart                                   1377 bytes
  lib/UI/widgets/fabMenu.dart                                      5313 bytes
  lib/UI/widgets/hold_to_repeat.dart                               1298 bytes
  lib/UI/widgets/midi_status_banner.dart                           3340 bytes
  lib/UI/widgets/rounded_icon_button.dart                          1081 bytes
  lib/UI/widgets/scrollParent.dart                                 1120 bytes
  lib/UI/widgets/scrollPicker.dart                                 5191 bytes
  lib/UI/widgets/search_field.dart                                  900 bytes
  lib/UI/widgets/syncing_banner.dart                               3646 bytes
  lib/UI/widgets/thickRangeSlider.dart                             8931 bytes
  lib/UI/widgets/thickSlider.dart                                  9359 bytes
  lib/UI/widgets/verticalThickSlider.dart                          8221 bytes
  lib/UI/widgets/common/blinkWidget.dart                           1273 bytes
  lib/UI/widgets/common/customPopupMenu.dart                      24667 bytes
  lib/UI/widgets/common/modeControlRegular.dart                    1021 bytes
  lib/UI/widgets/common/nestedWillPopScope.dart                    1561 bytes
  lib/UI/widgets/common/numberPicker.dart                          7358 bytes
  lib/UI/widgets/common/rounded_icon_button.dart                    836 bytes
  lib/UI/widgets/common/searchTextField.dart                        878 bytes
  lib/UI/widgets/presets/EffectChainBar.dart                       4153 bytes
  lib/UI/widgets/presets/EffectChainButton.dart                    3823 bytes
  lib/UI/widgets/presets/channelSelector.dart                     12692 bytes
  lib/UI/widgets/presets/effectEditor.dart                         2470 bytes
  lib/UI/widgets/presets/effectSelector.dart                      12137 bytes
  lib/UI/widgets/presets/trackEventsBlockInfo.dart                 1541 bytes
  lib/UI/widgets/presets/effectEditors/EqualizerEditor.dart        3267 bytes
  lib/UI/widgets/presets/effectEditors/SlidersEditor.dart          8363 bytes
  lib/UI/widgets/presets/preset_list/presetEffectPreview.dart      2973 bytes
  lib/UI/widgets/presets/preset_list/presetItem.dart               6136 bytes
  lib/UI/widgets/presets/preset_list/presetList.dart              19806 bytes
  lib/UI/widgets/presets/preset_list/presetListMethods.dart        2584 bytes
  lib/UI/widgets/presets/preset_list/preset_widget.dart            7801 bytes
  lib/UI/widgets/presets/preset_list/presets_popup_menus.dart      3414 bytes
  lib/audio/audioEditor.dart                                      16946 bytes
  lib/audio/automationController.dart                             13239 bytes
  lib/audio/setlistPage.dart                                      11884 bytes
  lib/audio/setlistsPage.dart                                      8869 bytes
  lib/audio/tracksPage.dart                                       18099 bytes
  lib/audio/models/jamTrack.dart                                   2272 bytes
  lib/audio/models/setlist.dart                                    1344 bytes
  lib/audio/models/trackAutomation.dart                            2953 bytes
  lib/audio/models/waveform_data.dart                              3429 bytes
  lib/audio/online_sources/YoutubeSource.dart                      2020 bytes
  lib/audio/online_sources/backingTracksCoSource.dart              1742 bytes
  lib/audio/online_sources/guitarBackingTracksSource.dart          2439 bytes
  lib/audio/online_sources/onlineSource.dart                        322 bytes
  lib/audio/online_sources/onlineTrack.dart                         346 bytes
  lib/audio/online_sources/sourceResolver.dart                     1190 bytes
  lib/audio/setlist_player/setlistPlayerState.dart                 7177 bytes
  lib/audio/trackdata/trackData.dart                               7584 bytes
  lib/audio/widgets/eventEditor.dart                               5829 bytes
  lib/audio/widgets/jamtracksView.dart                             1057 bytes
  lib/audio/widgets/loopPanel.dart                                 2593 bytes
  lib/audio/widgets/painted_waveform.dart                         10482 bytes
  lib/audio/widgets/presetsPanel.dart                              3275 bytes
  lib/audio/widgets/setlistPlayer.dart                            14609 bytes
  lib/audio/widgets/speedPanel.dart                                3978 bytes
  lib/audio/widgets/waveform_painter.dart                          4411 bytes
  lib/audio/widgets/media_library/albumTracks.dart                 4896 bytes
  lib/audio/widgets/media_library/artistAlbums.dart                2498 bytes
  lib/audio/widgets/media_library/media_browse.dart                4728 bytes
  lib/audio/widgets/online_source/online_source.dart               2207 bytes
  lib/audio/widgets/online_source/search_screen.dart               8097 bytes
  lib/bluetooth/NuxDeviceControl.dart                             19370 bytes
  lib/bluetooth/PresetPreloader.dart                              26923 bytes
  lib/bluetooth/bleMidiHandler.dart                                6849 bytes
  lib/bluetooth/ble_controllers/BLEController.dart                 6464 bytes
  lib/bluetooth/ble_controllers/DummyBLEController.dart            1037 bytes
  lib/bluetooth/ble_controllers/FlutterBluePluginController.dart     9147 bytes
  lib/bluetooth/ble_controllers/FlutterBluePlusController.dart    15390 bytes
  lib/bluetooth/ble_controllers/FlutterReactiveBle.dart            8338 bytes
  lib/bluetooth/ble_controllers/MightyBle.dart                     5694 bytes
  lib/bluetooth/ble_controllers/QuickBlueController.dart           8865 bytes
  lib/bluetooth/ble_controllers/WebBleController.dart              5703 bytes
  lib/bluetooth/ble_controllers/WinBleController.dart              9204 bytes
  lib/bluetooth/devices/NuxConstants.dart                         20242 bytes
  lib/bluetooth/devices/NuxDevice.dart                            25477 bytes
  lib/bluetooth/devices/NuxFXID.dart                               3193 bytes
  lib/bluetooth/devices/NuxMighty2040BT.dart                       4434 bytes
  lib/bluetooth/devices/NuxMighty8BT.dart                          3371 bytes
  lib/bluetooth/devices/NuxMighty8BTMk2.dart                       8486 bytes
  lib/bluetooth/devices/NuxMightyLite.dart                         3501 bytes
  lib/bluetooth/devices/NuxMightyLiteMk2.dart                      6549 bytes
  lib/bluetooth/devices/NuxMightyNamPro.dart                       1881 bytes
  lib/bluetooth/devices/NuxMightyPlugAir.dart                      7520 bytes
  lib/bluetooth/devices/NuxMightyPlugPro.dart                      8356 bytes
  lib/bluetooth/devices/NuxMightySpace.dart                        2615 bytes
  lib/bluetooth/devices/NuxReorderableDevice.dart                  1346 bytes
  lib/bluetooth/devices/communication/communication.dart           3902 bytes
  lib/bluetooth/devices/communication/liteCommunication.dart       7614 bytes
  lib/bluetooth/devices/communication/liteMk2Communication.dart     1177 bytes
  lib/bluetooth/devices/communication/namProCommunication.dart    12818 bytes
  lib/bluetooth/devices/communication/plugAirCommunication.dart     7703 bytes
  lib/bluetooth/devices/communication/plugProCommunication.dart    30297 bytes
  lib/bluetooth/devices/device_data/drumstyles.dart                5886 bytes
  lib/bluetooth/devices/device_data/processors_list.dart          10634 bytes
  lib/bluetooth/devices/effects/MidiControllerHandles.dart        15586 bytes
  lib/bluetooth/devices/effects/NoiseGate.dart                     4632 bytes
  lib/bluetooth/devices/effects/Processor.dart                     5128 bytes
  lib/bluetooth/devices/effects/lite/Ambience.dart                 8426 bytes
  lib/bluetooth/devices/effects/lite/Amps.dart                     2235 bytes
  lib/bluetooth/devices/effects/lite/Modulation.dart               4245 bytes
  lib/bluetooth/devices/effects/liteMk2/delay.dart                 5917 bytes
  lib/bluetooth/devices/effects/liteMk2/efx.dart                   5518 bytes
  lib/bluetooth/devices/effects/liteMk2/modulation.dart            1684 bytes
  lib/bluetooth/devices/effects/liteMk2/reverb.dart                3139 bytes
  lib/bluetooth/devices/effects/mighty_2040bt/Amps.dart            2756 bytes
  lib/bluetooth/devices/effects/mighty_2040bt/Delay.dart           4376 bytes
  lib/bluetooth/devices/effects/mighty_2040bt/Modulation.dart      3451 bytes
  lib/bluetooth/devices/effects/mighty_2040bt/Reverb.dart          3363 bytes
  lib/bluetooth/devices/effects/mighty_8bt/Amps.dart               2696 bytes
  lib/bluetooth/devices/effects/mighty_8bt/Delay.dart              5265 bytes
  lib/bluetooth/devices/effects/mighty_8bt/Modulation.dart         4244 bytes
  lib/bluetooth/devices/effects/mighty_8bt/Reverb.dart             4116 bytes
  lib/bluetooth/devices/effects/mighty_nam/CutEQ.dart              1508 bytes
  lib/bluetooth/devices/effects/mighty_nam/DaisyWah.dart           1914 bytes
  lib/bluetooth/devices/effects/mighty_nam/ExtraFX.dart            6690 bytes
  lib/bluetooth/devices/effects/mighty_nam/NamAmp.dart             3268 bytes
  ... (339 additional files omitted from tree)
```

## Source & Config Snapshot (15/241 files, mode=sliced)
### `pubspec.yaml` (5054 bytes, 157 lines)
```yaml
    1: name: mighty_plug_manager
    2: description: Custom mighty plug/air managing app
    3: 
    4: # The following line prevents the package from being accidentally published to
    5: # pub.dev using `pub publish`. This is preferred for private packages.
    6: publish_to: 'none' # Remove this line if you wish to publish to pub.dev
    7: 
    8: # The following defines the version and build number for your application.
    9: # A version number is three numbers separated by dots, like 1.2.43
   10: # followed by an optional build number separated by a +.
   11: # Both the version and the builder number may be overridden in flutter
   12: # build by specifying --build-name and --build-number, respectively.
   13: # In Android, build-name is used as versionName while build-number used as versionCode.
   14: # Read more about Android versioning at https://developer.android.com/studio/publish/versioning
   15: # In iOS, build-name is used as CFBundleShortVersionString while build-number used as CFBundleVersion.
   16: # Read more about iOS versioning at
   17: # https://developer.apple.com/library/archive/documentation/General/Reference/InfoPlistKeyReference/Articles/CoreFoundationKeys.html
   18: version: 1.0.18+68
   19: 
   20: environment:
   21:   sdk: ">=3.0.0 <=4.0.0"
   22: 
   23: dependencies:
   24:   flutter:
   25:     sdk: flutter
   26:   permission_handler: ^11.3.1
   27:   path_provider: ^2.0.10
   28:   html: ^0.15.0
   29:   just_audio: ^0.9.20
   30: 
   31:   tinycolor2: ^3.0.1
   32: 
   33:   wakelock_plus: ^1.2.10
   34:   package_info_plus: ^8.1.3
   35:   device_info_plus: ^11.2.1
   36:   url_launcher: ^6.3.1
   37: 
   38:   drag_and_drop_lists:
   39:     path: ./plugins/drag_and_drop_list
   40:   
   41:   #modified to include qr scanning from gallery (for android only)
   42:   #and to make it null safe
   43:   qr_utils:
   44:     path: ./plugins/qr_utils-0.1.5
   45: 
   46:   audio_waveform:
   47:     path: ./plugins/audio_waveform
   48:   youtube_explode_dart: ^2.0.2
   49:   
   50:   #modified audio_picker to allow multiple file selection
   51:   #note the ios version does not have the multi file fix
   52:   #maybe don't show it in ios altogether
   53:   audio_picker:
   54:     path: ./plugins/audio_picker
   55:   file_picker:
   56:     path: ./plugins/file_picker
   57:   #modified to work on ios but not tested
   58:   on_audio_query_forked: ^2.9.1
   59: 
   60:   page_view_indicators: ^2.0.0
   61:   uuid: ^3.0.1
   62:   marquee_text: ^2.5.0+1
   63: 
   64:   flutter_blue_plus:
   65:     path: ./plugins/flutter_blue_plus
   66: 
   67:   flutter_web_bluetooth: ^0.2.0
   68:   
   69:   mighty_ble:
   70:     path: ./plugins/mighty_ble
   71: 
   72:  # flutter_reactive_ble: ^5.0.3
   73: 
   74:   flutter_midi_command:
   75:     path: ./plugins/flutter_midi_command/flutter_midi_command-0.3.7
   76:   
   77:   undo: ^1.4.0
   78:   flutter_typeahead: ^5.2.0
   79:   
   80:   screenshot: ^3.0.0
   81:   share_plus: ^10.1.4
   82:   convert: ^3.0.1
   83:   pocketbase: ^0.16.0
   84: 
   85:   #webview_flutter: ^4.4.2
   86:   #http: ^1.1.0
   87: 
   88:   # The following adds the Cupertino Icons font to your application.
   89:   # Use with the CupertinoIcons class for iOS style icons.
   90:   # cupertino_icons: ^0.1.3
   91: 
   92: dev_dependencies:
   93:   flutter_launcher_icons: ^0.11.0
   94:   flutter_test:
   95:     sdk: flutter
   96: 
   97:   # The "flutter_lints" package below contains a set of recommended lints to
   98:   # encourage good coding practices. The lint set provided by the package is
   99:   # activated in the `analysis_options.yaml` file located at the root of your
  100:   # package. See that file for information about deactivating specific lint
  101:   # rules and activating additional ones.
  102:   flutter_lints: ^2.0.0
  103:   
  104: flutter_icons:
  105:   android: "launcher_icon"
  106:   ios: false
  107:   image_path: "assets/icon_big.png"
  108:   adaptive_icon_background: "#ffffff"
  109:   adaptive_icon_foreground: "assets/icon_adaptive.png"
  110: 
  111: # For information on the generic Dart part of this file, see the
  112: # following page: https://dart.dev/tools/pub/pubspec
  113: 
  114: # The following section is specific to Flutter.
  115: flutter:
  116: 
  117:   # The following line ensures that the Material Icons font is
  118:   # included with your application, so that you can use the icons in
  119:   # the material Icons class.
  120:   uses-material-design: true
  121: 
  122:   # To add assets to your application, add an assets section, like this:
  123:   # assets must be at 2 spaces, the files at 4
  124:   assets:
  125:     - assets/audio/calibration.wav
  126:     - assets/images/
  127:   #   - images/a_dot_burr.jpeg
  128:   #   - images/a_dot_ham.jpeg
  129: 
  130:   # An image asset can refer to one or more resolution-specific "variants", see
  131:   # https://flutter.dev/assets-and-images/#resolution-aware.
  132: 
  133:   # For details regarding adding assets from package dependencies, see
  134:   # https://flutter.dev/assets-and-images/#from-packages
  135: 
  136:   # To add custom fonts to your application, add a fonts section here,
  137:   # in this "flutter" section. Each entry in this list should have a
  138:   # "family" key with the font family name, and a "fonts" key with a
  139:   # list giving the asset and other descriptors for the font. For
  140:   # example:
  141:   fonts:
  142:     - family: MightierIcons
  143:       fonts:
  144:         - asset: assets/fonts/MightierIcons.ttf
  145:   #   - family: Schyler
  146:   #     fonts:
  147:   #       - asset: fonts/Schyler-Regular.ttf
  148:   #       - asset: fonts/Schyler-Italic.ttf
  149:   #         style: italic
  150:   #   - family: Trajan Pro
  151:   #     fonts:
  152:   #       - asset: fonts/TrajanPro.ttf
  153:   #       - asset: fonts/TrajanPro_Bold.ttf
  154:   #         weight: 700
  155:   #
  156:   # For details regarding fonts from package dependencies,
  157:   # see https://flutter.dev/custom-fonts/#from-packages
```

### `analysis_options.yaml` (1564 bytes, 37 lines)
```yaml
    1: # This file configures the analyzer, which statically analyzes Dart code to
    2: # check for errors, warnings, and lints.
    3: #
    4: # The issues identified by the analyzer are surfaced in the UI of Dart-enabled
    5: # IDEs (https://dart.dev/tools#ides-and-editors). The analyzer can also be
    6: # invoked from the command line by running `flutter analyze`.
    7: 
    8: # The following line activates a set of recommended lints for Flutter apps,
    9: # packages, and plugins designed to encourage good coding practices.
   10: analyzer:
   11:   exclude:
   12:     - build/**
   13:     - android/**
   14:     - ios/**
   15:     - web/**
   16:     - windows/**
   17:     - linux/**
   18: include: package:flutter_lints/flutter.yaml
   19: 
   20: linter:
   21:   # The lint rules applied to this project can be customized in the
   22:   # section below to disable rules from the `package:flutter_lints/flutter.yaml`
   23:   # included above or to enable additional rules. A list of all available lints
   24:   # and their documentation is published at
   25:   # https://dart-lang.github.io/linter/lints/index.html.
   26:   #
   27:   # Instead of disabling a lint rule for the entire project in the
   28:   # section below, it can also be suppressed for a single line of code
   29:   # or a specific dart file by using the `// ignore: name_of_lint` and
   30:   # `// ignore_for_file: name_of_lint` syntax on the line or in the file
   31:   # producing the lint.
   32:   rules:
   33:     # avoid_print: false  # Uncomment to disable the `avoid_print` rule
   34:     # prefer_single_quotes: true  # Uncomment to enable the `prefer_single_quotes` rule
   35: 
   36: # Additional information about this file can be found at
   37: # https://dart.dev/guides/language/analysis-options
```

### `README.md` (2725 bytes, 49 lines)
```markdown
    1: # Mightier Amp
    2: Alternative app for controlling NUX Mighty amps series.
    3: 
    4: ## Features
    5: This app aims to cover all the functionality of the original app plus many enhancements:
    6: - Ability to save presets locally on your mobile device and export them to share with others.
    7: - Remote control using a MIDI controller or a HID device. Both USB and Bluetooth MIDI controllers are supported.
    8: - Landscape mode.
    9: - Improved Jam Tracks functionality. Select any audio file in your device, add events like loop points, preset changes and others at any point and play along.
   10: - The app unlocks 8 secret amp models in Mighty Plug Pro and Mighty Space: Twin Rvb, Class A15, Vibro King, Budda, Brit Blues, Match D30, Brit 2000 and Uber HiGain
   11: - Tempo/Beat Trainer
   12: - Various other enhancements.
   13: 
   14: ## Supported Amps
   15: 
   16: 1.Mighty Plug / Mighty Air  
   17: 2.Mighty Plug Pro / Mighty Space  
   18: 3.Mighty Lite BT MKII  
   19: 4.Mighty 8 BT\*\*  
   20: 5.Mighty 20 BT \*\* / Mighty 40 BT \*\*
   21: 6.Mighty BT Lite / AirBorne Go\*\* / GUO AN\*\*  
   22: 
   23: \*\* These amps are not tested and might not work.  
   24: 
   25: ## Helpful Resources
   26: Check out the great video tutorial series created by Diego Zuccotti, where he walks through the features and functionality of the app, and the usage of the NUX amps in general.  
   27: [Click here to watch!](https://www.youtube.com/@TutoJam)
   28: 
   29: Facebook groups for presets sharing and amps discussion:  
   30: [Mighty Plug/Mighty Air](https://www.facebook.com/groups/nuxmightyplugairgroup/)  
   31: [Mighty Plug Pro/Mighty Space](https://www.facebook.com/groups/mightyplugpro/)  
   32: 
   33: ## Download
   34: 
   35: [<img src="https://play.google.com/intl/en_us/badges/images/generic/en-play-badge.png"
   36:      alt="Get it on Google Play"
   37:      height="80">](https://play.google.com/store/apps/details?id=com.tuntori.mightieramp)
   38: [<img src="docs/ios_web_generic.png"
   39:      alt="Get it on Google Play"
   40:      height="82">](https://apps.apple.com/us/app/mightier-amp/id6447451371)
   41: [<img src="https://fdroid.gitlab.io/artwork/badge/get-it-on.png"
   42:      alt="Get it on F-Droid"
   43:      height="80">](https://f-droid.org/packages/com.tuntori.mightieramp/)
   44: 
   45: ## Donation
   46: Mightier Amp is an open-source project that I am developing in my free time. If you find the app useful and would like to support its development, please consider making a donation. Your contribution will help me invest more time into the development of the app. Thank you for your support!
   47: 
   48: <a href='https://ko-fi.com/tuntori' target='_blank'><img height='35' style='border:0px;height:46px;' src='https://az743702.vo.msecnd.net/cdn/kofi3.png?v=0' border='0' alt='Buy Me a Coffee at ko-fi.com' />
   49: &nbsp;&nbsp;[![paypal](https://www.paypalobjects.com/en_US/i/btn/btn_donateCC_LG.gif)](https://www.paypal.com/donate?hosted_button_id=FZWWAM4NUFRPC)  
```

### `lib/main.dart` (2457 bytes, 85 lines)
```dart
    1: // (c) 2020-2021 Dian Iliev (Tuntorius)
    2: // This code is licensed under MIT license (see LICENSE.md for details)
    3: 
    4: import 'dart:async';
    5: 
    6: import 'package:flutter/foundation.dart';
    7: import 'package:flutter/gestures.dart';
    8: import 'package:flutter/material.dart';
    9: import 'package:mighty_plug_manager/UI/pages/DebugConsolePage.dart';
   10: import 'package:mighty_plug_manager/platform/presetsStorage.dart';
   11: import 'package:mighty_plug_manager/platform/simpleSharedPrefs.dart';
   12: 
   13: //pages
   14: import 'UI/mainTabs.dart';
   15: import 'UI/theme.dart';
   16: import 'audio/trackdata/trackData.dart';
   17: import 'bluetooth/NuxDeviceControl.dart';
   18: 
   19: import 'modules/cloud/cloudManager.dart';
   20: 
   21: final navigatorKey = GlobalKey<NavigatorState>();
   22: final bucketGlobal = PageStorageBucket();
   23: 
   24: void main() {
   25:   runZoned(() {
   26:     WidgetsFlutterBinding.ensureInitialized();
   27:     SharedPrefs prefs = SharedPrefs();
   28: 
   29:     prefs.waitLoading().then((value) {
   30:       bool isDark = prefs.getValue(SettingsKeys.darkMode, true);
   31:       themeModeNotifier.value = isDark ? ThemeMode.dark : ThemeMode.light;
   32: 
   33:       PresetsStorage storage = PresetsStorage();
   34:       storage.init().then((value) => mainRunApp());
   35:     });
   36:   }, zoneSpecification: ZoneSpecification(
   37:       print: (Zone self, ZoneDelegate parent, Zone zone, String line) {
   38:     parent.print(zone, line);
   39:     DebugConsole.print(line);
   40:   }));
   41: }
   42: 
   43: mainRunApp() {
   44:   if (kDebugMode) CloudManager.instance.initialize();
   45: 
   46:   runApp(const App());
   47: }
   48: 
   49: class App extends StatefulWidget {
   50:   const App({Key? key}) : super(key: key);
   51: 
   52:   @override
   53:   State createState() => _AppState();
   54: }
   55: 
   56: class _AppState extends State<App> {
   57:   NuxDeviceControl device = NuxDeviceControl.instance();
   58:   SharedPrefs prefs = SharedPrefs();
   59:   TrackData trackData = TrackData();
   60: 
   61:   @override
   62:   Widget build(BuildContext context) {
   63:     return ValueListenableBuilder<ThemeMode>(
   64:       valueListenable: themeModeNotifier,
   65:       builder: (context, ThemeMode mode, child) {
   66:         return MaterialApp(
   67:           title: 'Mightier Amp',
   68:           theme: getLightTheme(),
   69:           darkTheme: getDarkTheme(),
   70:           themeMode: mode,
   71:           home: MainTabs(),
   72:           scrollBehavior: const MaterialScrollBehavior().copyWith(
   73:             dragDevices: {
   74:               PointerDeviceKind.mouse,
   75:               PointerDeviceKind.touch,
   76:               PointerDeviceKind.stylus,
   77:               PointerDeviceKind.unknown
   78:             },
   79:           ),
   80:           navigatorKey: navigatorKey,
   81:         );
   82:       },
   83:     );
   84:   }
   85: }
```

### `android/app/build.gradle` (2593 bytes, 98 lines)
```groovy
    1: plugins {
    2:     id "com.android.application"
    3:     id "org.jetbrains.kotlin.android"
    4:     id "dev.flutter.flutter-gradle-plugin"
    5: }
    6: 
    7: def localProperties = new Properties()
    8: def localPropertiesFile = rootProject.file('local.properties')
    9: if (localPropertiesFile.exists()) {
   10:     localPropertiesFile.withReader('UTF-8') { reader ->
   11:         localProperties.load(reader)
   12:     }
   13: }
   14: 
   15: def flutterVersionCode = localProperties.getProperty('flutter.versionCode') ?: '1'
   16: def flutterVersionName = localProperties.getProperty('flutter.versionName') ?: '1.0'
   17: 
   18: def keystoreProperties = new Properties()
   19: def keystorePropertiesFile = rootProject.file('key.properties')
   20: if (keystorePropertiesFile.exists()) {
   21:     keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
   22: }
   23: 
   24: android {
   25:     compileSdk 36
   26:     compileSdkVersion 36
   27: 
   28:     namespace 'com.tuntori.mightieramp'
   29: 
   30:     compileOptions {
   31:         sourceCompatibility JavaVersion.VERSION_17
   32:         targetCompatibility JavaVersion.VERSION_17
   33:     }
   34: 
   35:     kotlinOptions {
   36:         jvmTarget = "17"
   37:     }
   38: 
   39:     sourceSets {
   40:         main.java.srcDirs += 'src/main/kotlin'
   41:     }
   42: 
   43:     lintOptions {
   44:         disable 'InvalidPackage'
   45:     }
   46: 
   47:     defaultConfig {
   48:         applicationId "com.tuntori.mightieramp"
   49:         minSdkVersion 24
   50:         targetSdkVersion 34
   51:         versionCode flutterVersionCode.toInteger()
   52:         versionName flutterVersionName
   53:         multiDexEnabled true
   54:     }
   55: 
   56:     signingConfigs {
   57:         release {
   58:             if (keystoreProperties['storeFile'] != null) {
   59:                 keyAlias keystoreProperties['keyAlias']
   60:                 keyPassword keystoreProperties['keyPassword']
   61:                 storeFile file(keystoreProperties['storeFile'])
   62:                 storePassword keystoreProperties['storePassword']
   63:             }
   64:         }
   65:     }
   66: 
   67:     buildTypes {
   68:         debug {
   69:             defaultConfig.minSdkVersion 24
   70:             applicationIdSuffix ".debug"
   71:         }
   72:         profile {
   73:             defaultConfig.minSdkVersion 24
   74:             applicationIdSuffix ".debug"
   75:         }
   76:         release {
   77:             // Fallback to debug signing if key.properties is missing
   78:             if (keystoreProperties['storeFile'] != null) {
   79:                 signingConfig signingConfigs.release
   80:             } else {
   81:                 signingConfig signingConfigs.debug
   82:             }
   83:             minifyEnabled true
   84:             shrinkResources true
   85:             ndk {
   86:                 abiFilters 'armeabi-v7a', 'x86_64', 'arm64-v8a'
   87:             }
   88:         }
   89:     }
   90: }
   91: 
   92: flutter {
   93:     source '../..'
   94: }
   95: 
   96: dependencies {
   97:     implementation 'androidx.multidex:multidex:2.0.1'
   98: }
```

### `ios/Runner/Info.plist` (4392 bytes, 144 lines)
```xml
    1: <?xml version="1.0" encoding="UTF-8"?>
    2: <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
    3: <plist version="1.0">
    4: <dict>
    5: 	<key>CADisableMinimumFrameDurationOnPhone</key>
    6: 	<true/>
    7: 	<key>CFBundleDevelopmentRegion</key>
    8: 	<string>$(DEVELOPMENT_LANGUAGE)</string>
    9: 	<key>CFBundleDocumentTypes</key>
   10: 	<array>
   11: 		<dict>
   12: 			<key>CFBundleTypeName</key>
   13: 			<string>JSON Document</string>
   14: 			<key>CFBundleTypeRole</key>
   15: 			<string>Editor</string>
   16: 			<key>LSHandlerRank</key>
   17: 			<string>Owner</string>
   18: 			<key>LSItemContentTypes</key>
   19: 			<array>
   20: 				<string>public.json</string>
   21: 			</array>
   22: 		</dict>
   23: 		<dict>
   24: 			<key>CFBundleTypeExtensions</key>
   25: 			<array>
   26: 				<string>nuxpreset</string>
   27: 			</array>
   28: 			<key>CFBundleTypeName</key>
   29: 			<string>NUX Preset</string>
   30: 			<key>CFBundleTypeRole</key>
   31: 			<string>Editor</string>
   32: 			<key>LSHandlerRank</key>
   33: 			<string>Owner</string>
   34: 			<key>LSItemContentTypes</key>
   35: 			<array>
   36: 				<string>com.tuntori.nuxpreset</string>
   37: 			</array>
   38: 		</dict>
   39: 	</array>
   40: 	<key>CFBundleExecutable</key>
   41: 	<string>$(EXECUTABLE_NAME)</string>
   42: 	<key>CFBundleIdentifier</key>
   43: 	<string>$(PRODUCT_BUNDLE_IDENTIFIER)</string>
   44: 	<key>CFBundleInfoDictionaryVersion</key>
   45: 	<string>6.0</string>
   46: 	<key>CFBundleName</key>
   47: 	<string>Mightier Amp</string>
   48: 	<key>CFBundlePackageType</key>
   49: 	<string>APPL</string>
   50: 	<key>CFBundleShortVersionString</key>
   51: 	<string>$(FLUTTER_BUILD_NAME)</string>
   52: 	<key>CFBundleSignature</key>
   53: 	<string>????</string>
   54: 	<key>CFBundleVersion</key>
   55: 	<string>$(FLUTTER_BUILD_NUMBER)</string>
   56: 	<key>ITSAppUsesNonExemptEncryption</key>
   57: 	<false/>
   58: 	<key>LSRequiresIPhoneOS</key>
   59: 	<true/>
   60: 	<key>LSSupportsOpeningDocumentsInPlace</key>
   61: 	<true/>
   62: 	<key>NSAppleMusicUsageDescription</key>
   63: 	<string>The app uses music as backing tracks that are streamed to the connected guitar amplifier</string>
   64: 	<key>NSBluetoothAlwaysUsageDescription</key>
   65: 	<string>Bluetooth Low Energy is used to connect to a BLE enabled guitar amplifier</string>
   66: 	<key>NSBluetoothPeripheralUsageDescription</key>
   67: 	<string>Bluetooth Low Energy is used to connect to a BLE enabled guitar amplifier</string>
   68: 	<key>NSCameraUsageDescription</key>
   69: 	<string>This app uses camera to scan QR codes that contain preset data for the connected amplifier</string>
   70: 	<key>NSPhotoLibraryUsageDescription</key>
   71: 	<string>This app lets you scan a photo containing QR code with amp preset data.</string>
   72: 	<key>UIApplicationSceneManifest</key>
   73: 	<dict>
   74: 		<key>UIApplicationSupportsMultipleScenes</key>
   75: 		<false/>
   76: 		<key>UISceneConfigurations</key>
   77: 		<dict>
   78: 			<key>UIWindowSceneSessionRoleApplication</key>
   79: 			<array>
   80: 				<dict>
   81: 					<key>UISceneClassName</key>
   82: 					<string>UIWindowScene</string>
   83: 					<key>UISceneConfigurationName</key>
   84: 					<string>flutter</string>
   85: 					<key>UISceneDelegateClassName</key>
   86: 					<string>FlutterSceneDelegate</string>
   87: 					<key>UISceneStoryboardFile</key>
   88: 					<string>Main</string>
   89: 				</dict>
   90: 			</array>
   91: 		</dict>
   92: 	</dict>
   93: 	<key>UIApplicationSupportsIndirectInputEvents</key>
   94: 	<true/>
   95: 	<key>UIBackgroundModes</key>
   96: 	<array>
   97: 		<string>audio</string>
   98: 		<string>bluetooth-central</string>
   99: 	</array>
  100: 	<key>UIFileSharingEnabled</key>
  101: 	<true/>
  102: 	<key>UILaunchStoryboardName</key>
  103: 	<string>LaunchScreen</string>
  104: 	<key>UIMainStoryboardFile</key>
  105: 	<string>Main</string>
  106: 	<key>UISupportedInterfaceOrientations</key>
  107: 	<array>
  108: 		<string>UIInterfaceOrientationPortrait</string>
  109: 		<string>UIInterfaceOrientationLandscapeLeft</string>
  110: 		<string>UIInterfaceOrientationLandscapeRight</string>
  111: 	</array>
  112: 	<key>UISupportedInterfaceOrientations~ipad</key>
  113: 	<array>
  114: 		<string>UIInterfaceOrientationPortrait</string>
  115: 		<string>UIInterfaceOrientationPortraitUpsideDown</string>
  116: 		<string>UIInterfaceOrientationLandscapeLeft</string>
  117: 		<string>UIInterfaceOrientationLandscapeRight</string>
  118: 	</array>
  119: 	<key>UIViewControllerBasedStatusBarAppearance</key>
  120: 	<false/>
  121: 	<key>UTImportedTypeDeclarations</key>
  122: 	<array>
  123: 		<dict>
  124: 			<key>UTTypeConformsTo</key>
  125: 			<array>
  126: 				<string>public.json</string>
  127: 			</array>
  128: 			<key>UTTypeDescription</key>
  129: 			<string>NUX Preset</string>
  130: 			<key>UTTypeIconFiles</key>
  131: 			<array/>
  132: 			<key>UTTypeIdentifier</key>
  133: 			<string>com.tuntori.nuxpreset</string>
  134: 			<key>UTTypeTagSpecification</key>
  135: 			<dict>
  136: 				<key>public.filename-extension</key>
  137: 				<array>
  138: 					<string>nuxpreset</string>
  139: 				</array>
  140: 			</dict>
  141: 		</dict>
  142: 	</array>
  143: </dict>
  144: </plist>
```

### `LICENSE.md` (1083 bytes, 9 lines)
```markdown
    1: MIT License
    2: 
    3: Copyright (c) 2020-2021 Dian Iliev (Tuntorius)
    4: 
    5: Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:
    6: 
    7: The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.
    8: 
    9: THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
```

### `PRIVACY_POLICY.md` (1301 bytes, 17 lines)
```markdown
    1: # Privacy Policy
    2: 
    3: I (Diyan Iliev) built the Mightier Amp app as an Open Source app. This SERVICE is provided by me at no cost and is intended for use as is.
    4: 
    5: This page is used to inform visitors regarding my policies with the collection, use, and disclosure of Personal Information if anyone decided to use my Service.
    6: 
    7: If you choose to use my Service, then you agree to the collection and use of information in relation to this policy. The Personal Information that I collect is used for providing and improving the Service. I will not use or share your information with anyone except as described in this Privacy Policy.
    8: 
    9: The terms used in this Privacy Policy have the same meanings as in our Terms and Conditions, which is accessible at Mightier Amp unless otherwise defined in this Privacy Policy.
   10: ## Data Collection
   11: Mightier Amp app does not collect any personal data from its users. 
   12: ## Third-Party Services
   13: Mightier Amp does not use third-party data collection services. 
   14: ## Contact Us
   15: If you have any questions or concerns about our privacy practices, please contact us at mightieramp@gmail.com.
   16: ## Changes to This Policy
   17: I may update this Privacy Policy from time to time. If I make any material changes to how the data is collected, used, or shared, I will reflect the changes on this page.
```

### `THIRD_PARTY_NOTICES.md` (563278 bytes — skipped, exceeds `--max-kb` limit)

### `lib/UI/mainTabs.dart` (11414 bytes, 349 lines)
```dart
    1: import 'dart:async';
    2: 
    3: import 'package:flutter/material.dart';
    4: import 'package:flutter/services.dart';
    5: import 'package:mighty_plug_manager/UI/pages/drumsPage.dart';
    6: import 'package:mighty_plug_manager/UI/utils.dart';
    7: import 'package:mighty_plug_manager/UI/widgets/NuxAppBar.dart';
    8: 
    9: import '../bluetooth/NuxDeviceControl.dart';
   10: import '../bluetooth/bleMidiHandler.dart';
   11: import '../bluetooth/ble_controllers/BLEController.dart';
   12: import '../main.dart';
   13: import '../midi/MidiControllerManager.dart';
   14: import '../platform/platformUtils.dart';
   15: import 'pages/jamTracks.dart';
   16: import 'pages/presetEditor.dart';
   17: import 'pages/settings.dart';
   18: import 'popups/alertDialogs.dart';
   19: import 'theme.dart';
   20: import 'widgets/VolumeDrawer.dart';
   21: import 'widgets/syncing_banner.dart';
   22: import 'widgets/midi_status_banner.dart';
   23: import 'widgets/app_drawer.dart';
   24: import 'widgets/bottomBar.dart';
   25: import 'widgets/common/nestedWillPopScope.dart';
   26: import 'widgets/presets/preset_list/presetList.dart';
   27: 
   28: class MainTabs extends StatefulWidget {
   29:   final MidiControllerManager midiMan = MidiControllerManager();
   30: 
   31:   MainTabs({Key? key}) : super(key: key);
   32: 
   33:   @override
   34:   State<MainTabs> createState() => MainTabsState();
   35: }
   36: 
   37: class MainTabsState extends State<MainTabs> with TickerProviderStateMixin {
   38:   int _currentIndex = 0;
   39:   late BuildContext dialogContext;
   40:   late TabController controller;
   41:   late TabVisibilityController _visibilityController;
   42:   late final List<Widget> _tabs;
   43: 
   44:   bool isBottomDrawerOpen = false;
   45: 
   46:   bool connectionFailed = false;
   47:   late Timer _timeout;
   48:   StateSetter? dialogSetState;
   49: 
   50:   @override
   51:   void initState() {
   52:     if (!AppThemeConfig.allowRotation) {
   53:       SystemChrome.setPreferredOrientations(
   54:           [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
   55:     } else {
   56:       SystemChrome.setPreferredOrientations([
   57:         DeviceOrientation.portraitUp,
   58:         DeviceOrientation.portraitDown,
   59:         DeviceOrientation.landscapeLeft,
   60:         DeviceOrientation.landscapeRight
   61:       ]);
   62:     }
   63: 
   64:     super.initState();
   65: 
   66:     _visibilityController = TabVisibilityController(5);
   67: 
   68:     //add 5 pages widgets
   69:     _tabs = [
   70:       const PresetEditor(),
   71:       PresetList(
   72:           visibilityEventHandler: _visibilityController.getEventHandler(1)),
   73:       const DrumsPage(),
   74:       const JamTracks(),
   75:       const Settings(),
   76:     ];
   77: 
   78:     controller =
   79:         TabController(initialIndex: 0, length: _tabs.length, vsync: this);
   80: 
   81:     NuxDeviceControl.instance().connectStatus.listen(connectionStateListener);
   82:     NuxDeviceControl.instance().addListener(onDeviceChanged);
   83: 
   84:     BLEMidiHandler.instance().initBle(bleErrorHandler);
   85:   }
   86: 
   87:   void bleErrorHandler(BleError error, dynamic data) {
   88:     {
   89:       switch (error) {
   90:         case BleError.unavailable:
   91:           if (!PlatformUtils.isIOS) {
   92:             AlertDialogs.showInfoDialog(context,
   93:                 title: "Warning!",
   94:                 description: "Your device does not support bluetooth!",
   95:                 confirmButton: "OK");
   96:           }
   97:           break;
   98:         case BleError.permissionDenied:
   99:           AlertDialogs.showLocationPrompt(context, false, null);
  100:           break;
  101:         case BleError.locationServiceOff:
  102:           AlertDialogs.showInfoDialog(context,
  103:               title: "Location service is disabled!",
  104:               description:
  105:                   "Please, enable location service. It is required for Bluetooth connection to work.",
  106:               confirmButton: "OK");
  107:           break;
  108:         case BleError.scanPermissionDenied:
  109:           AlertDialogs.showInfoDialog(context,
  110:               title: "Bluetooth permissions required!",
  111:               description:
  112:                   "Please, grant bluetooth scan and connect permissions. They are required for Mightier Amp to work.",
  113:               confirmButton: "OK");
  114:           break;
  115:       }
  116:     }
  117:   }
  ... (169 middle lines omitted in --sliced mode) ...
  287:                     child: const VolumeSlider(),
  288:                   ),
  289:                 const SyncingBanner(),
  290:                 const MidiStatusBanner(),
  291:               ],
  292:             ),
  293:             bottomNavigationBar: layoutMode == LayoutMode.navBar
  294:                 ? GestureDetector(
  295:                     onVerticalDragUpdate: _onBottomBarSwipe,
  296:                     child: BottomBar(
  297:                       index: _currentIndex,
  298:                       onTap: _onSwitchPageIndex,
  299:                     ),
  300:                   )
  301:                 : null,
  302:           ),
  303:         ),
  304:       ),
  305:     );
  306:   }
  307: 
  308:   void _onBottomBarSwipe(DragUpdateDetails details) {
  309:     if (details.delta.dy < 0) {
  310:       setState(() {
  311:         isBottomDrawerOpen = true;
  312:       });
  313:     } else {
  314:       setState(() {
  315:         isBottomDrawerOpen = false;
  316:       });
  317:     }
  318:   }
  319: 
  320:   void _onSwitchPageIndex(int index) {
  321:     setState(() {
  322:       _visibilityController.onTabChanged(_currentIndex, index);
  323:       _currentIndex = index;
  324:       controller.animateTo(_currentIndex);
  325:     });
  326:   }
  327: }
  328: 
  329: class TabVisibilityEventHandler {
  330:   void Function()? onTabSelected;
  331:   void Function()? onTabDeselected;
  332: }
  333: 
  334: class TabVisibilityController {
  335:   late List<TabVisibilityEventHandler> eventHandlers;
  336:   TabVisibilityController(int tabAmount) {
  337:     eventHandlers =
  338:         List.generate(tabAmount, (index) => TabVisibilityEventHandler());
  339:   }
  340: 
  341:   TabVisibilityEventHandler getEventHandler(int tab) {
  342:     return eventHandlers[tab];
  343:   }
  344: 
  345:   void onTabChanged(int oldTab, int newTab) {
  346:     eventHandlers[oldTab].onTabDeselected?.call();
  347:     eventHandlers[newTab].onTabSelected?.call();
  348:   }
  349: }
```

### `lib/UI/mightierIcons.dart` (2209 bytes, 54 lines)
```dart
    1: /// Flutter icons MightierIcons
    2: /// Copyright (C) 2021 by original authors @ fluttericon.com, fontello.com
    3: /// This font was generated by FlutterIcon.com, which is derived from Fontello.
    4: ///
    5: /// To use this font, place it in your fonts/ directory and include the
    6: /// following in your pubspec.yaml
    7: ///
    8: /// flutter:
    9: ///   fonts:
   10: ///    - family:  MightierIcons
   11: ///      fonts:
   12: ///       - asset: fonts/MightierIcons.ttf
   13: ///
   14: ///
   15: /// * Font Awesome 5, Copyright (C) 2016 by Dave Gandy
   16: ///         Author:    Dave Gandy
   17: ///         License:   SIL (https://github.com/FortAwesome/Font-Awesome/blob/master/LICENSE.txt)
   18: ///         Homepage:  http://fortawesome.github.com/Font-Awesome/
   19: ///
   20: import 'package:flutter/widgets.dart';
   21: 
   22: class MightierIcons {
   23:   MightierIcons._();
   24: 
   25:   static const _kFontFam = 'MightierIcons';
   26:   static const String? _kFontPkg = null;
   27: 
   28:   static const IconData tag =
   29:       IconData(0xe800, fontFamily: _kFontFam, fontPackage: _kFontPkg);
   30:   static const IconData amp =
   31:       IconData(0xe801, fontFamily: _kFontFam, fontPackage: _kFontPkg);
   32:   static const IconData cabinet =
   33:       IconData(0xe802, fontFamily: _kFontFam, fontPackage: _kFontPkg);
   34:   static const IconData gate =
   35:       IconData(0xe803, fontFamily: _kFontFam, fontPackage: _kFontPkg);
   36:   static const IconData pedal =
   37:       IconData(0xe804, fontFamily: _kFontFam, fontPackage: _kFontPkg);
   38:   static const IconData sliders =
   39:       IconData(0xe805, fontFamily: _kFontFam, fontPackage: _kFontPkg);
   40:   static const IconData compressor =
   41:       IconData(0xe806, fontFamily: _kFontFam, fontPackage: _kFontPkg);
   42:   static const IconData sinewave =
   43:       IconData(0xe807, fontFamily: _kFontFam, fontPackage: _kFontPkg);
   44:   static const IconData repeat =
   45:       IconData(0xe808, fontFamily: _kFontFam, fontPackage: _kFontPkg);
   46:   static const IconData repeat_a =
   47:       IconData(0xe809, fontFamily: _kFontFam, fontPackage: _kFontPkg);
   48:   static const IconData repeat_ab =
   49:       IconData(0xe80a, fontFamily: _kFontFam, fontPackage: _kFontPkg);
   50:   static const IconData tuner =
   51:       IconData(0xe80c, fontFamily: _kFontFam, fontPackage: _kFontPkg);
   52:   static const IconData drum =
   53:       IconData(0xf569, fontFamily: _kFontFam, fontPackage: _kFontPkg);
   54: }
```

### `lib/UI/theme.dart` (6275 bytes, 179 lines)
```dart
    1: // (c) 2020-2021 Dian Iliev (Tuntorius)
    2: // This code is licensed under MIT license (see LICENSE.md for details)
    3: 
    4: import 'package:flutter/material.dart';
    5: 
    6: final ValueNotifier<ThemeMode> themeModeNotifier =
    7:     ValueNotifier<ThemeMode>(ThemeMode.dark);
    8: 
    9: class AppThemeConfig {
   10:   static double dragHandlesWidth = 56;
   11:   static bool allowRotation = true;
   12:   static TextStyle ListTileHeaderStyle =
   13:       const TextStyle(color: Colors.lightBlue, fontWeight: FontWeight.bold);
   14: 
   15:   static double toggleButtonHeight(bool hasLongNames) {
   16:     if (hasLongNames) return 48;
   17:     return 40;
   18:   }
   19: }
   20: 
   21: ThemeData getTheme() {
   22:   return getDarkTheme();
   23: }
   24: 
   25: ThemeData getDarkTheme() {
   26:   return ThemeData(
   27:     brightness: Brightness.dark,
   28:     colorScheme: ColorScheme(
   29:       brightness: Brightness.dark,
   30:       primary: Colors.blue,
   31:       onPrimary: Colors.white,
   32:       secondary: Colors.white,
   33:       onSecondary: Colors.grey,
   34:       error: Colors.red,
   35:       onError: Colors.white,
   36:       surface: Colors.grey[900]!,
   37:       onSurface: Colors.white,
   38:     ),
   39:     scaffoldBackgroundColor: Colors.black,
   40:     primaryColor: Colors.black,
   41:     hintColor: Colors.blue[300],
   42:     disabledColor: Colors.grey[700],
   43:     unselectedWidgetColor: Colors.white,
   44:     inputDecorationTheme: InputDecorationTheme(
   45:         labelStyle: const TextStyle(color: Colors.white),
   46:         focusedBorder: const UnderlineInputBorder(
   47:             borderSide: BorderSide(color: Colors.white)),
   48:         enabledBorder: UnderlineInputBorder(
   49:             borderSide: BorderSide(color: Colors.grey[600]!))),
   50:     checkboxTheme:
   51:         CheckboxThemeData(fillColor: WidgetStateColor.resolveWith((states) {
   52:       return Colors.white;
   53:     }), checkColor: WidgetStateColor.resolveWith((states) {
   54:       return Colors.black;
   55:     })),
   56:     bottomNavigationBarTheme: BottomNavigationBarThemeData(
   57:       type: BottomNavigationBarType.fixed,
   58:       backgroundColor: Colors.black,
   59:       selectedItemColor: Colors.white,
   60:       unselectedItemColor: Colors.grey[500],
   61:       selectedIconTheme: const IconThemeData(
   62:         size: 40,
   63:       ),
   64:       unselectedIconTheme: const IconThemeData(
   65:         size: 30,
   66:       ),
   67:     ),
   68:     textButtonTheme: TextButtonThemeData(style:
   69:         ButtonStyle(foregroundColor: WidgetStateColor.resolveWith((states) {
   70:       if (states.contains(WidgetState.disabled)) return Colors.grey[700]!;
   71:       return Colors.grey[300]!;
   72:     }))),
   73:     elevatedButtonTheme: ElevatedButtonThemeData(
   74:         style: ButtonStyle(
   75:       backgroundColor: WidgetStateColor.resolveWith((states) {
   76:         if (states.contains(WidgetState.disabled)) return Colors.grey[700]!;
   77:         return Colors.blue;
   78:       }),
   79:       foregroundColor: WidgetStateColor.resolveWith((states) {
   80:         if (states.contains(WidgetState.disabled)) return Colors.grey;
   81:         return Colors.white;
   82:       }),
   83:     )),
   84:     dialogTheme: DialogThemeData(
   85:       contentTextStyle: const TextStyle(color: Colors.white),
   86:       backgroundColor: Colors.grey[900],
   87:     ),
   88:     toggleButtonsTheme: ToggleButtonsThemeData(
   89:       color: Colors.grey[600],
   90:       selectedColor: Colors.white,
   91:       borderColor: Colors.grey[800],
   92:       selectedBorderColor: Colors.grey[800],
   93:       fillColor: Colors.transparent,
   94:       borderWidth: 2,
   95:       borderRadius: const BorderRadius.all(Radius.circular(12)),
   96:     ),
   97:     popupMenuTheme: PopupMenuThemeData(color: Colors.grey[900]),
   98:     dividerTheme:
   99:         const DividerThemeData(color: Colors.grey, indent: 15, endIndent: 15),
  100:   );
  101: }
  102: 
  103: ThemeData getLightTheme() {
  104:   return ThemeData(
  105:     brightness: Brightness.light,
  106:     colorScheme: ColorScheme(
  107:       brightness: Brightness.light,
  108:       primary: Colors.blue,
  109:       onPrimary: Colors.white,
  110:       secondary: Colors.blueAccent,
  111:       onSecondary: Colors.white,
  112:       error: Colors.red,
  113:       onError: Colors.white,
  114:       surface: Colors.grey[100]!,
  115:       onSurface: Colors.black87,
  116:     ),
  117:     scaffoldBackgroundColor: Colors.white,
  118:     primaryColor: Colors.blue,
  119:     hintColor: Colors.blue[700],
  120:     disabledColor: Colors.grey[400],
  121:     unselectedWidgetColor: Colors.black54,
  122:     inputDecorationTheme: const InputDecorationTheme(
  123:         labelStyle: TextStyle(color: Colors.black87),
  124:         focusedBorder: UnderlineInputBorder(
  125:             borderSide: BorderSide(color: Colors.blue)),
  126:         enabledBorder: UnderlineInputBorder(
  127:             borderSide: BorderSide(color: Colors.grey))),
  128:     checkboxTheme:
  129:         CheckboxThemeData(fillColor: WidgetStateColor.resolveWith((states) {
  130:       return Colors.blue;
  131:     }), checkColor: WidgetStateColor.resolveWith((states) {
  132:       return Colors.white;
  133:     })),
  134:     bottomNavigationBarTheme: BottomNavigationBarThemeData(
  135:       type: BottomNavigationBarType.fixed,
  136:       backgroundColor: Colors.grey[200],
  137:       selectedItemColor: Colors.blue[800],
  138:       unselectedItemColor: Colors.grey[600],
  139:       selectedIconTheme: const IconThemeData(
  140:         size: 40,
  141:       ),
  142:       unselectedIconTheme: const IconThemeData(
  143:         size: 30,
  144:       ),
  145:     ),
  146:     textButtonTheme: TextButtonThemeData(style:
  147:         ButtonStyle(foregroundColor: WidgetStateColor.resolveWith((states) {
  148:       if (states.contains(WidgetState.disabled)) return Colors.grey[400]!;
  149:       return Colors.blue[800]!;
  150:     }))),
  151:     elevatedButtonTheme: ElevatedButtonThemeData(
  152:         style: ButtonStyle(
  153:       backgroundColor: WidgetStateColor.resolveWith((states) {
  154:         if (states.contains(WidgetState.disabled)) return Colors.grey[400]!;
  155:         return Colors.blue;
  156:       }),
  157:       foregroundColor: WidgetStateColor.resolveWith((states) {
  158:         if (states.contains(WidgetState.disabled)) return Colors.grey;
  159:         return Colors.white;
  160:       }),
  161:     )),
  162:     dialogTheme: const DialogThemeData(
  163:       contentTextStyle: TextStyle(color: Colors.black87),
  164:       backgroundColor: Colors.white,
  165:     ),
  166:     toggleButtonsTheme: ToggleButtonsThemeData(
  167:       color: Colors.grey[700],
  168:       selectedColor: Colors.blue[800],
  169:       borderColor: Colors.grey[300],
  170:       selectedBorderColor: Colors.blue,
  171:       fillColor: Colors.blue[50],
  172:       borderWidth: 2,
  173:       borderRadius: const BorderRadius.all(Radius.circular(12)),
  174:     ),
  175:     popupMenuTheme: const PopupMenuThemeData(color: Colors.white),
  176:     dividerTheme:
  177:         const DividerThemeData(color: Colors.grey, indent: 15, endIndent: 15),
  178:   );
  179: }
```

### `lib/UI/utils.dart` (607 bytes, 19 lines)
```dart
    1: import 'package:flutter/widgets.dart';
    2: 
    3: enum LayoutMode { navBar, drawer }
    4: 
    5: enum EditorLayoutMode { scroll, expand }
    6: 
    7: LayoutMode getLayoutMode(MediaQueryData mediaQuery) {
    8:   final screenWidth = mediaQuery.size.width;
    9:   final screenHeight = mediaQuery.size.height;
   10:   if (screenHeight > 650) return LayoutMode.navBar;
   11:   if (screenWidth >= 500) return LayoutMode.drawer;
   12:   return LayoutMode.navBar;
   13: }
   14: 
   15: EditorLayoutMode getEditorLayoutMode(MediaQueryData mediaQuery) {
   16:   final screenHeight = mediaQuery.size.height;
   17:   if (screenHeight <= 580) return EditorLayoutMode.scroll;
   18:   return EditorLayoutMode.expand;
   19: }
```

### `lib/UI/pages/DebugConsolePage.dart` (5434 bytes, 184 lines)
```dart
    1: import 'dart:io';
    2: 
    3: import 'package:flutter/material.dart';
    4: import 'package:flutter/services.dart';
    5: import 'package:path_provider/path_provider.dart';
    6: import 'package:share_plus/share_plus.dart';
    7: 
    8: import '../../bluetooth/NuxDeviceControl.dart';
    9: 
   10: class DebugConsole extends StatefulWidget {
   11:   static String output = "";
   12:   static final ValueNotifier<int> _revision = ValueNotifier<int>(0);
   13: 
   14:   const DebugConsole({Key? key}) : super(key: key);
   15: 
   16:   static void print(Object? value) {
   17:     output += "$value\n";
   18:     _revision.value++;
   19:   }
   20: 
   21:   static void printHex(List<int> array) {
   22:     output += '[ ';
   23:     output += array
   24:         .map((x) => '${x < 16 ? '0' : ''}${x.toRadixString(16)}')
   25:         .join(" ");
   26:     output += ']\n';
   27:     _revision.value++;
   28:   }
   29: 
   30:   static void printString(Object? value) {
   31:     output += "$value\n";
   32:     _revision.value++;
   33:   }
   34: 
   35:   @override
   36:   State<DebugConsole> createState() => _DebugConsoleState();
   37: }
   38: 
   39: class _DebugConsoleState extends State<DebugConsole> {
   40:   late final TextEditingController _controller;
   41:   bool _sharing = false;
   42: 
   43:   @override
   44:   void initState() {
   45:     super.initState();
   46:     _controller = TextEditingController(text: DebugConsole.output);
   47:     DebugConsole._revision.addListener(_onLogUpdated);
   48:   }
   49: 
   50:   @override
   51:   void dispose() {
   52:     DebugConsole._revision.removeListener(_onLogUpdated);
   53:     _controller.dispose();
   54:     super.dispose();
   55:   }
   56: 
   57:   void _onLogUpdated() {
   58:     if (!mounted) return;
   59:     _controller.text = DebugConsole.output;
   60:   }
   61: 
   62:   String _twoDigits(int n) => n.toString().padLeft(2, '0');
   63: 
   64:   Future<void> _shareLogFile() async {
   65:     if (_sharing) return;
   66:     if (DebugConsole.output.trim().isEmpty) {
   67:       ScaffoldMessenger.of(context).showSnackBar(
   68:         const SnackBar(content: Text("Debug console log is empty.")),
   69:       );
   70:       return;
   71:     }
   72: 
   73:     setState(() {
   74:       _sharing = true;
   75:     });
   76: 
   77:     try {
   78:       final box = context.findRenderObject() as RenderBox?;
   79:       final Rect? shareOrigin =
   80:           box != null ? (box.localToGlobal(Offset.zero) & box.size) : null;
   81: 
   82:       final DateTime now = DateTime.now();
   83:       final String stamp =
   84:           "${now.year}${_twoDigits(now.month)}${_twoDigits(now.day)}_"
   85:           "${_twoDigits(now.hour)}${_twoDigits(now.minute)}${_twoDigits(now.second)}";
   86: 
   87:       final ctrl = NuxDeviceControl.instance();
   88:       final String header =
   89:           "=== Mightier Amp Debug Log ($now) ===\n"
   90:           "Device Profile: ${ctrl.device.productName} (${ctrl.device.productStringId})\n"
   91:           "Connected: ${ctrl.isConnected}\n"
   92:           "=====================================\n\n";
   93: 
   94:       final Directory tempDir = await getTemporaryDirectory();
   95:       final File logFile =
   96:           File("${tempDir.path}/mightier_amp_debug_$stamp.log");
   97:       await logFile.writeAsString(header + DebugConsole.output, flush: true);
   98: 
   99:       await Share.shareXFiles(
  100:         [XFile(logFile.path, mimeType: 'text/plain')],
  101:         subject: "Mightier Amp Debug Log ($stamp)",
  102:         sharePositionOrigin: shareOrigin,
  103:       );
  104:     } catch (e) {
  105:       if (!mounted) return;
  106:       ScaffoldMessenger.of(context).showSnackBar(
  107:         SnackBar(content: Text("Failed to share log file: $e")),
  108:       );
  109:     } finally {
  110:       if (mounted) {
  111:         setState(() {
  112:           _sharing = false;
  113:         });
  114:       }
  115:     }
  116:   }
  117: 
  ... (4 middle lines omitted in --sliced mode) ...
  122:         title: const Text("Debug console"),
  123:         actions: [
  124:           IconButton(
  125:             tooltip: "Share Log File",
  126:             icon: const Icon(Icons.share),
  127:             onPressed: _sharing ? null : _shareLogFile,
  128:           ),
  129:         ],
  130:       ),
  131:       body: SafeArea(
  132:         child: Column(
  133:           children: [
  134:             Expanded(
  135:               child: Padding(
  136:                 padding: const EdgeInsets.symmetric(horizontal: 8.0),
  137:                 child: TextField(
  138:                   maxLines: null,
  139:                   readOnly: true,
  140:                   controller: _controller,
  141:                 ),
  142:               ),
  143:             ),
  144:             Padding(
  145:               padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
  146:               child: Wrap(
  147:                 spacing: 8,
  148:                 runSpacing: 8,
  149:                 alignment: WrapAlignment.center,
  150:                 children: [
  151:                   ElevatedButton.icon(
  152:                     onPressed: _sharing ? null : _shareLogFile,
  153:                     icon: const Icon(Icons.share, size: 18),
  154:                     label: const Text("Share File"),
  155:                   ),
  156:                   ElevatedButton(
  157:                     onPressed: () {
  158:                       Clipboard.setData(
  159:                           ClipboardData(text: DebugConsole.output));
  160:                       ScaffoldMessenger.of(context).showSnackBar(
  161:                         const SnackBar(
  162:                           content: Text("Copied logs to clipboard."),
  163:                           duration: Duration(seconds: 2),
  164:                         ),
  165:                       );
  166:                     },
  167:                     child: const Text("Copy"),
  168:                   ),
  169:                   ElevatedButton(
  170:                     onPressed: () {
  171:                       DebugConsole.output = "";
  172:                       _controller.clear();
  173:                     },
  174:                     child: const Text("Clear"),
  175:                   ),
  176:                 ],
  177:               ),
  178:             ),
  179:           ],
  180:         ),
  181:       ),
  182:     );
  183:   }
  184: }
```

### `lib/UI/pages/calibration.dart` (3649 bytes, 120 lines)
```dart
    1: // (c) 2020-2021 Dian Iliev (Tuntorius)
    2: // This code is licensed under MIT license (see LICENSE.md for details)
    3: 
    4: import 'dart:async';
    5: 
    6: import 'package:flutter/material.dart';
    7: import 'package:just_audio/just_audio.dart';
    8: import 'package:mighty_plug_manager/UI/widgets/common/nestedWillPopScope.dart';
    9: import 'package:mighty_plug_manager/platform/simpleSharedPrefs.dart';
   10: import '../../bluetooth/NuxDeviceControl.dart';
   11: import '../../bluetooth/devices/presets/preset_constants.dart';
   12: 
   13: class Calibration extends StatefulWidget {
   14:   const Calibration({Key? key}) : super(key: key);
   15: 
   16:   @override
   17:   State createState() => _CalibrationState();
   18: }
   19: 
   20: class _CalibrationState extends State<Calibration> {
   21:   int delay = 0;
   22:   late AudioPlayer player;
   23:   int nuxMode = 0;
   24:   bool toggled = false;
   25:   Color presetColor = PresetConstants.channelColorsPlug[0];
   26:   NuxDeviceControl devControl = NuxDeviceControl.instance();
   27:   StreamSubscription? _playerSub;
   28:   @override
   29:   void initState() {
   30:     super.initState();
   31:     player = AudioPlayer();
   32:     player.setAsset("assets/audio/calibration.wav");
   33:     player.setLoopMode(LoopMode.one);
   34:     player.play();
   35:     _playerSub = player
   36:         .createPositionStream(
   37:             steps: 99999999,
   38:             minPeriod: const Duration(milliseconds: 1),
   39:             maxPeriod: const Duration(milliseconds: 100))
   40:         .listen(onPositionUpdate);
   41:     delay = SharedPrefs().getInt(SettingsKeys.latency, 0);
   42:   }
   43: 
   44:   void onPositionUpdate(Duration pos) {
   45:     int posMs = pos.inMilliseconds;
   46:     if (posMs >= 500 + delay) {
   47:       if (!toggled) {
   48:         nuxMode++;
   49:         if (nuxMode > 2) nuxMode = 0;
   50:         devControl.changeDeviceChannel(nuxMode);
   51: 
   52:         setState(() {
   53:           presetColor = PresetConstants.channelColorsPlug[nuxMode];
   54:         });
   55: 
   56:         toggled = true;
   57:       }
   58:     } else {
   59:       toggled = false;
   60:     }
   61:   }
   62: 
   63:   @override
   64:   Widget build(BuildContext context) {
   65:     return NestedWillPopScope(
   66:       onWillPop: () async {
   67:         await player.stop();
   68:         _playerSub?.cancel();
   69:         await player.dispose();
   70: 
   71:         //reset to prevent device losing sync
   72:         NuxDeviceControl.instance().resetToChannelDefaults();
   73:         return true;
   74:       },
   75:       child: Scaffold(
   76:         appBar: AppBar(
   77:           title: const Text("Latency Calibration"),
   78:         ),
   79:         body: Padding(
   80:           padding: const EdgeInsets.all(8.0),
   81:           child: Column(
   82:             crossAxisAlignment: CrossAxisAlignment.center,
   83:             children: [
   84:               const Text(
   85:                 "Make sure the NUX device is connected in both Audio and App mode!",
   86:                 textAlign: TextAlign.center,
   87:               ),
   88:               const SizedBox(
   89:                 height: 20,
   90:               ),
   91:               const Text(
   92:                 "Adjust the slider so that the NUX light change and the audio clicks happen at the same time.",
   93:                 textAlign: TextAlign.center,
   94:               ),
   95:               // Text(
   96:               //   "The app uses this value to apply extra latency to the commands sent to the device",
   97:               //   textAlign: TextAlign.center,
   98:               // ),
   99:               Slider(
  100:                 value: delay.toDouble(),
  101:                 min: 0,
  102:                 max: 400,
  103:                 label: "$delay",
  104:                 divisions: 400,
  105:                 onChanged: (val) {
  106:                   setState(() {
  107:                     delay = val.round();
  108:                   });
  109:                 },
  110:                 onChangeEnd: (val) {
  111:                   SharedPrefs().setInt(SettingsKeys.latency, val.round());
  112:                 },
  113:               )
  114:             ],
  115:           ),
  116:         ),
  117:       ),
  118:     );
  119:   }
  120: }
```

